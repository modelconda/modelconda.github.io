# Architecture

Conda resolves the packages at installation time. `conda-model-core` fetches and verifies
model weights before passing them to the inference engine. You can try the plugin
in [your first model](../tutorials/first-model.md), or run a packaged application
without it in [your first application](https://modelconda.github.io/examples/tutorials/first-application/).

## The package graph

Arrows below mean a declared package dependency, not a network download.

```{mermaid}
:caption: An application declares its model, and the model declares its engine.
:alt: doc-summarizer depends on Qwen GGUF and conda-model-core. Qwen depends on the llama.cpp engine, which depends on the native llama.cpp runtime.

flowchart TD
    App["doc-summarizer"] --> Model["qwen2.5-0.5b: GGUF build"]
    App --> Runtime["conda-model-core"]
    App --> Mutex["model-format: gguf"]
    Model --> Engine["llamacpp-engine"]
    Model --> Runtime
    Engine --> Native["llama.cpp"]
    Engine --> Runtime
    Solver["Conda solver"] -. "resolves this graph" .-> App
    Ecosystem["Project channel + pkgs/main OR project forge channel + conda-forge"] -. "supplies packages" .-> Native
```

The solver chooses compatible package artifacts before fetching weights.
The application pins its GGUF build so classic-solver format preferences cannot
change its engine. Find other model variants in the [catalog](https://modelconda.github.io/recipes/packages/),
or declare these dependencies in your own recipe with
[package authoring](https://modelconda.github.io/recipes/package-authoring/).

## From pointer to verified weights

Normal model packages contain metadata only. Installation is lazy by default: weights stay at their
source until first `run`, `chat`, `serve`, or `decide`, or explicit `fetch`. A pointer records the
immutable source revision, exact size, and SHA-256 digest. Fetching does not invoke the package solver.

The optional conda plugin can prefetch at install time with `CONDA_MODEL_PREFETCH=1`, but only the
exact value `"1"` enables it; unset or any other value leaves it off. Conda offline mode skips prefetch
even with opt-in, and prefetch failures never abort the package transaction.

```{mermaid}
:caption: Verified materialization happens before inference.
:alt: A CLI or application asks conda-model-core to validate a pointer, reuse verified local data or download and verify remote bytes, then start the declared engine.

sequenceDiagram
    actor User
    participant CLI as conda model / cm / application
    participant Runtime as conda-model-core
    participant Cache as Local cache and prefix
    participant Remote as HTTPS weight source
    participant Engine as Declared inference engine
    User->>CLI: fetch or run installed model
    CLI->>Runtime: Load and validate schema-v2 pointer
    Runtime->>Cache: Check local files and verification stamps
    alt Verified bytes already available
        Cache-->>Runtime: Reuse verified weights
    else Weights absent
        Runtime->>Remote: Download immutable files to temporary storage
        Remote-->>Runtime: Weight bytes
        Runtime->>Runtime: Check exact size and SHA-256
        alt Verification fails
            Runtime-->>CLI: Fail without launching inference
        else Verification succeeds
            Runtime->>Cache: Atomically publish and materialize files
        end
    end
    opt run requested and verification succeeded
        Runtime->>Engine: Execute with verified weight paths
        Engine-->>User: Generated output
    end
```

Explicit `fetch` requests full verification. Later inference can reuse
verification stamps. A clean first use needs access to the remote files unless
a separately built package owns the weight payload. Read the
[materialization reference](https://modelconda.github.io/conda-model/how-it-works/#materialization-and-failures)
for ownership, concurrency, and cleanup details.

## Server launch metadata

Every engine package installs a `conda-model-engine.json` descriptor, even when its `serve` map is
empty. The proposed portable contract covers `schema_version`, `engine`, `runtime`, and `serve`: the
serve entry selects a task's binary and argument template, API protocol and endpoint, authentication,
and user-argument policy. Conda-model extends it with `module`, `run`, and `chat` for its own
execution paths. Python adapters are the extension path for new engines; native modes are built into
`conda-model-core`. The pointer's optional `engine_args` supplies model-specific flags for serving and
llama.cpp's temporary decision server.

Serving composes the resolved binary, substituted descriptor template, authentication, pointer
`engine_args`, and user flags in that order. A descriptor without `auth` cannot honor `--api-key`, so
`conda-model-core` refuses that request. A missing descriptor is an installation error with a reinstall
instruction, never a reason to use a hardcoded fallback. Conda-model also requires decision run
metadata to serve a decision model safely; if it is absent, upgrade the engine. See the
[engine descriptor contract](https://modelconda.github.io/conda-model/how-it-works/#engine-descriptor-contract) and
[engine authoring guide](https://modelconda.github.io/recipes/package-authoring/#add-an-engine) for the validation rules.

## Three interfaces, one core package

```{mermaid}
:caption: Workspace orchestration and the optional plugin do not replace conda-model-core.
:alt: A workspace manifest manages a locked application environment. The optional conda model plugin, manager-neutral cm command, and applications all use conda-model-core, which dispatches to installed engines.

flowchart TD
    Manifest["conda.toml + local conda.lock"] --> Workspace["conda-workspaces: install and tasks"]
    Workspace --> Prefix["Application environment"]
    Plugin["Optional host plugin: conda model"] --> Runtime["Shared conda-model-core"]
    Plugin -. "-p selects target prefix" .-> Prefix
    Prefix --> App["doc-summarizer"]
    Prefix --> CM["cm: plugin-free CLI"]
    App --> Runtime
    CM --> Runtime
    Runtime --> Weights["Verified model files"]
    Runtime --> Engine["Installed engine and native runtime"]
```

Declare repeatable application tasks with the
[workspace guide](https://modelconda.github.io/examples/how-to/use-workspaces/). The
[command reference](https://modelconda.github.io/conda-model/reference/commands/) explains which commands run in the
conda host and which run inside the target environment. Without the plugin, `cm` from
`conda-model-core` runs the same models under conda or
[pixi](https://modelconda.github.io/conda-model/pixi/).

## What the graph does not guarantee

- CUDA and platform requirements are package constraints. VRAM refusal requires
  the optional plugin to report capacity and successfully complete its check.
- A package lock fixes package artifacts, while the pointer fixes weight bytes.
  Neither proves that the model is suitable for a particular workload.
- A normal pointer package is not offline-ready before verified fetching.
- Installing an engine does not prove inference on hardware that has not been tested.

Continue with [why models belong in the solve](../why.md) for motivation, or
[the implementation reference](https://modelconda.github.io/conda-model/how-it-works/) for exact files and behaviors.
