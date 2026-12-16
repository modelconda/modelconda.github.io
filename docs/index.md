# conda-model

Declare the model your application needs as a package dependency. Conda installs
the application with a compatible inference engine and native runtime.

Model packages contain small pointers to weight files at immutable revisions.
Installation is lazy by default: weights download on first `run`/`chat`/`serve`/`decide`
or explicit `fetch`. `conda-model-core` checks their size and SHA-256 digest before inference.

With the conda plugin, `CONDA_MODEL_PREFETCH=1` is the only opt-in for install-time
prefetch; unset or any other value leaves it off. Conda offline mode skips prefetch
even with opt-in, and prefetch failures never abort installation.

Engine packages install [serve descriptors](how-it-works.md#engine-descriptor-contract), while
pointers own model-specific `engine_args`. Inspect an environment with `cm list [--json]` or
`conda model list --json`; the [JSON inventory](reference/commands.md#installed-model-inventory)
includes weight presence, serve metadata, and the declared GPU-memory floor.

:::{important}
This is an unreleased prototype. Build the checked-in recipes to try it locally.
There is no published project channel yet. Hardware requirements can reject
incompatible installations, but VRAM checks require the optional plugin and
reported capacity. Real NVIDIA inference remains unverified.
:::

::::{grid} 1 2 2 2
:gutter: 3

:::{grid-item-card} Tutorials
:link: tutorials/index
:link-type: doc

Install an application and run your first packaged model.
:::

:::{grid-item-card} How-to guides
:link: how-to/index
:link-type: doc

Build packages, use a workspace, and reproduce model workflows.
:::

:::{grid-item-card} Reference
:link: reference/index
:link-type: doc

Look up packages, supported commands, platforms, and pointer metadata.
:::

:::{grid-item-card} Explanation
:link: explanation/index
:link-type: doc

Understand how the packages work together, and where the prototype stops.
:::
::::

## Follow the model through the system

[Project source on GitHub](https://github.com/modelconda/modelconda.github.io)
is available to authorized repository readers.

1. [Install and inspect a model](tutorials/first-model.md) with `conda model`.
2. [Run an application](tutorials/first-application.md) whose recipe declares that model.
3. [Repeat the workflow in a workspace](how-to/use-workspaces.md) with tasks and a lock.
4. [Read the architecture](explanation/architecture.md) to connect package resolution,
   verified fetching, and inference.

The application tutorial uses `doc-summarizer`, which depends on Qwen 0.5B in
GGUF format and llama.cpp. The application runs without the model plugin.

```{toctree}
:hidden:

tutorials/index
how-to/index
reference/index
explanation/index
```
