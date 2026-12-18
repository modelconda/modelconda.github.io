# ModelConda

Declare the model your application needs as a package dependency. Conda installs
the application with a compatible inference engine and native runtime.

Model packages contain small pointers to weight files at immutable revisions.
Installation is lazy by default: weights download on first `run`/`chat`/`serve`/`decide`
or explicit `fetch`. `conda-model-core` checks their size and SHA-256 digest before inference.

With the conda plugin, `CONDA_MODEL_PREFETCH=1` is the only opt-in for install-time
prefetch; unset or any other value leaves it off. Conda offline mode skips prefetch
even with opt-in, and prefetch failures never abort installation.

Engine packages install [serve descriptors](https://modelconda.github.io/conda-model/how-it-works/#engine-descriptor-contract), while
pointers own model-specific `engine_args`. Inspect an environment with `cm list [--json]` or
`conda model list --json`; the [JSON inventory](https://modelconda.github.io/conda-model/reference/commands/#installed-model-inventory)
includes weight presence, serve metadata, and the declared GPU-memory floor.

:::{important}
ModelConda is in an early release. The packages are published to the `modelconda` channel for
Linux (x86-64 and ARM64), Windows (x86-64), and macOS on Apple Silicon. The solver refuses builds
that need more GPU memory than the machine has only when the optional `conda model` plugin is
installed and can read the GPU's capacity. Inference on NVIDIA GPUs hasn't been verified yet.
:::

::::{grid} 1 2 2 2
:gutter: 3

:::{grid-item-card} Tutorials
:link: tutorials/index
:link-type: doc

Install and run your first packaged model.
:::

:::{grid-item-card} Explanation
:link: explanation/index
:link-type: doc

How models, engines, and runtimes depend on each other, and why.
:::

:::{grid-item-card} conda-model
:link: https://modelconda.github.io/conda-model/

The `conda model` plugin, `cm`, commands, and the pointer format.
:::

:::{grid-item-card} Recipes
:link: https://modelconda.github.io/recipes/

The package catalog, and how to write a recipe for a model or engine.
:::

:::{grid-item-card} Examples
:link: https://modelconda.github.io/examples/

Applications that depend on models, workspaces, and serving many models.
:::
::::

## Follow the model through the system

The source is in the [modelconda](https://github.com/modelconda) organization on GitHub.

1. [Install and inspect a model](tutorials/first-model.md) with `conda model`.
2. [Run an application](https://modelconda.github.io/examples/tutorials/first-application/) whose recipe declares that model.
3. [Repeat the workflow in a workspace](https://modelconda.github.io/examples/how-to/use-workspaces/) with tasks and a lock.
4. [Read the architecture](explanation/architecture.md) to connect package resolution,
   verified fetching, and inference.

The application tutorial uses `doc-summarizer`, which depends on Qwen 0.5B in
GGUF format and llama.cpp. The application runs without the model plugin.

```{toctree}
:hidden:

tutorials/index
explanation/index
```
