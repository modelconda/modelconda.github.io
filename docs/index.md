# ModelConda

Declare the model your application needs as a package dependency, and conda installs the
application together with the model, a compatible inference engine, and its native runtime.

A model package contains a small pointer to the weight files at a fixed revision, not the weights
themselves. The weights download the first time the model runs, or when you fetch them, and
`conda-model-core` checks each file's size and SHA-256 digest before the engine sees it.

```bash
conda install -n base -c modelconda conda-model
conda create -n qwen
conda model install -n qwen -c modelconda qwen2.5-0.5b
conda model run -n qwen qwen2.5-0.5b "In one sentence, what is conda?"
```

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
