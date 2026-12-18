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
    Ecosystem["modelconda channel + conda-forge"] -. "supplies packages" .-> Native
```

The solver picks compatible packages before any weights are fetched. The application pins its
GGUF build, so the classic solver's format preferences can't change its engine. Find other model variants in the [catalog](https://modelconda.github.io/recipes/packages/),
or declare these dependencies in your own recipe with
[package authoring](https://modelconda.github.io/recipes/package-authoring/).

## From pointer to verified weights

A model package contains only metadata. The weights stay at their source until the first `run`,
`chat`, `serve`, or `decide`, or an explicit `fetch`. The pointer records the immutable source
revision, the exact size, and the SHA-256 digest of each file. Fetching doesn't involve the package
solver.

The conda plugin can fetch the weights at install time when `CONDA_MODEL_PREFETCH=1` is set. Only
the exact value `"1"` turns this on. Conda's offline mode skips it, and a failed prefetch never
aborts the package transaction.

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

An explicit `fetch` always verifies every file. Later runs can reuse the record of that verification.
The first use needs access to the remote files, unless a separately built package ships the
weights. Read the
[materialization reference](https://modelconda.github.io/conda-model/how-it-works/#materialization-and-failures)
for ownership, concurrency, and cleanup details.

## Server launch metadata

Every engine package installs a `conda-model-engine.json` descriptor, even when its `serve` map is
empty. The proposed portable format covers `schema_version`, `engine`, `runtime`, and `serve`. A
serve entry names a task's binary and argument template, its API protocol and endpoint, its
authentication, and which user arguments it accepts. conda-model adds `module`, `run`, and `chat`
for its own ways of running a model. New engines are added as Python adapters, while the native
modes are built into `conda-model-core`. The pointer's optional `engine_args` adds model-specific
flags for serving and for llama.cpp's temporary decision server.

To serve a model, `conda-model-core` combines the resolved binary, the descriptor's template with its
placeholders filled in, the authentication, the pointer's `engine_args`, and the user's flags, in that
order. A descriptor without `auth` can't honor `--api-key`, so `conda-model-core` refuses that
request. A missing descriptor is an installation error that tells the user to reinstall, and never a
reason to fall back to hardcoded arguments. Serving a decision model also needs the engine's
decision run metadata. If it's missing, the engine needs an upgrade. See the
[engine descriptor contract](https://modelconda.github.io/conda-model/how-it-works/#engine-descriptor-contract) and
[engine authoring guide](https://modelconda.github.io/recipes/package-authoring/#add-an-engine) for the validation rules.

## Three interfaces, one core package

```{mermaid}
:caption: Workspace orchestration and the optional plugin do not replace conda-model-core.
:alt: A workspace manifest manages a locked application environment. The optional conda model plugin, manager-neutral cm command, and applications all use conda-model-core, which dispatches to installed engines.

flowchart TD
    Manifest["Workspace manifest + lock file"] --> Workspace["conda-workspaces or pixi: install and tasks"]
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

- CUDA and platform requirements are package constraints. A refusal for too little GPU memory only
  happens when the optional plugin reports the GPU's capacity and its check completes.
- A lock file fixes the packages, and the pointer fixes the weight files. Neither shows that the
  model suits a particular workload.
- A model package doesn't work offline until its weights have been fetched and verified.
- Installing an engine doesn't show that inference works on hardware nobody has tested.

Read [why make a model a dependency](../why.md) for the motivation, or
[how it works](https://modelconda.github.io/conda-model/how-it-works/) for the exact files and behavior.
