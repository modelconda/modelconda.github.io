# Architecture

Conda resolves the packages at installation time. The runtime fetches and verifies
model weights before passing them to the inference engine. You can try the plugin
in [your first model](../tutorials/first-model.md), or run a packaged application
without it in [your first application](../tutorials/first-application.md).

## The package graph

Arrows below mean a declared package dependency, not a network download.

```{mermaid}
:caption: An application declares its model, and the model declares its engine.
:alt: doc-summarizer depends on Qwen GGUF and the shared runtime. Qwen depends on the llama.cpp engine, which depends on the native llama.cpp runtime.

flowchart TD
    App["doc-summarizer"] --> Model["qwen2.5-0.5b: GGUF build"]
    App --> Runtime["conda-model-runtime"]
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
change its engine. Find other model variants in the [catalog](../packages.md),
or declare these dependencies in your own recipe with
[package authoring](../package-authoring.md).

## From pointer to verified weights

Normal model packages contain metadata. The weight files stay at their source
until the runtime fetches them. A pointer records the immutable source revision,
exact size, and SHA-256 digest. Fetching does not invoke the package solver.

```{mermaid}
:caption: Verified materialization happens before inference.
:alt: A CLI or application asks the runtime to validate a pointer, reuse verified local data or download and verify remote bytes, then start the declared engine.

sequenceDiagram
    actor User
    participant CLI as conda model / cm / application
    participant Runtime as Shared runtime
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
[materialization reference](../how-it-works.md#materialization-and-failures)
for ownership, concurrency, and cleanup details.

## Three interfaces, one runtime

```{mermaid}
:caption: Workspace orchestration and the optional plugin do not replace the model runtime.
:alt: A workspace manifest manages a locked application environment. The optional conda model plugin, manager-neutral cm command, and applications all use the shared runtime, which dispatches to installed engines.

flowchart TD
    Manifest["conda.toml + local conda.lock"] --> Workspace["conda-workspaces: install and tasks"]
    Workspace --> Prefix["Application environment"]
    Plugin["Optional host plugin: conda model"] --> Runtime["Shared conda-model-runtime"]
    Plugin -. "-p selects target prefix" .-> Prefix
    Prefix --> App["doc-summarizer"]
    Prefix --> CM["cm: plugin-free CLI"]
    App --> Runtime
    CM --> Runtime
    Runtime --> Weights["Verified model files"]
    Runtime --> Engine["Installed engine and native runtime"]
```

Declare repeatable application tasks with the
[workspace guide](../how-to/use-workspaces.md). The
[command reference](../reference/commands.md) explains which commands run in the
conda host and which run inside the target environment. For a plugin-free
installation, follow the [Pixi guide](../pixi.md).

## What the graph does not guarantee

- CUDA and platform requirements are package constraints. VRAM refusal requires
  the optional plugin to report capacity and successfully complete its check.
- A package lock fixes package artifacts, while the pointer fixes weight bytes.
  Neither proves that the model is suitable for a particular workload.
- A normal pointer package is not offline-ready before verified fetching.
- Installing an engine does not prove inference on hardware that has not been tested.

Continue with [why models belong in the solve](../why.md) for motivation, or
[the implementation reference](../how-it-works.md) for exact files and behaviors.
