# Your first model

Install a model, look at what it installed, and run a prompt. Each step has commands for conda and
for pixi. With conda, the `conda model` plugin provides the commands. With pixi, the `cm` command
that comes with every model does the same work.

{{ first_model_demo }}

## Before you start

::::{tab-set}
:sync-group: tool

:::{tab-item} conda
:sync: conda

You need conda 25.5 or newer with conda-forge as its channel. If you don't have conda yet,
install [Miniforge](https://conda-forge.org/download/), which sets that up.

The packages come from the `modelconda` channel, which is built against conda-forge, so the
commands add it with `-c modelconda`. If your conda uses the defaults channel instead, write
`--override-channels -c modelconda -c conda-forge` wherever this page says `-c modelconda`.
:::

:::{tab-item} pixi
:sync: pixi

You need [pixi](https://pixi.sh/latest/installation/).

The packages come from the `modelconda` channel, which is built against conda-forge, so the
workspace lists both channels.
:::
::::

The packages run on Linux (x86-64 and ARM64), Windows (x86-64), and macOS on Apple Silicon. The
model in this tutorial, Qwen 2.5 0.5B, downloads **491 MB** of weights on first use.

## Set up

::::{tab-set}
:sync-group: tool

:::{tab-item} conda
:sync: conda

Install the `conda-model` plugin into your base environment, where conda runs, then create an
environment for the model:

```bash
conda install -n base -c modelconda conda-model
conda create -n qwen
```
:::

:::{tab-item} pixi
:sync: pixi

Create a workspace for the model:

```bash
pixi init qwen -c modelconda -c conda-forge
cd qwen
```
:::
::::

## Install the model

::::{tab-set}
:sync-group: tool

:::{tab-item} conda
:sync: conda

```bash
conda model install -n qwen -c modelconda qwen2.5-0.5b
```
:::

:::{tab-item} pixi
:sync: pixi

```bash
pixi add qwen2.5-0.5b
```
:::
::::

Both install the default build: GGUF weights with Q4_K_M quantization. The model package depends on `llamacpp-engine`, which brings in llama.cpp, so the engine and its
runtime come in the same step. The
[architecture graph](../explanation/architecture.md#the-package-graph) shows those dependencies.

## Look at what you installed

::::{tab-set}
:sync-group: tool

:::{tab-item} conda
:sync: conda

```bash
conda model list -n qwen
conda model info -n qwen qwen2.5-0.5b
```
:::

:::{tab-item} pixi
:sync: pixi

```bash
pixi run cm list
```
:::
::::

The model package contains a small pointer file, not the weights. The pointer names the files,
their sizes and SHA-256 digests, and the engine. `conda model info` shows all of it.

## Download the weights

::::{tab-set}
:sync-group: tool

:::{tab-item} conda
:sync: conda

```bash
conda model fetch -n qwen qwen2.5-0.5b
```
:::

:::{tab-item} pixi
:sync: pixi

```bash
pixi run cm fetch qwen2.5-0.5b
```
:::
::::

`fetch` downloads the weights and checks them against the sizes and digests in the pointer. If you
skip this step, `run` downloads them on first use.

## Run a prompt

::::{tab-set}
:sync-group: tool

:::{tab-item} conda
:sync: conda

```bash
conda model run -n qwen qwen2.5-0.5b \
  "Explain why an application might declare its model as a dependency in one sentence."
```
:::

:::{tab-item} pixi
:sync: pixi

```bash
pixi run cm run qwen2.5-0.5b \
  "Explain why an application might declare its model as a dependency in one sentence."
```
:::
::::

llama.cpp generates the answer, and it may also print its own startup and timing output. The model
is small enough to try the workflow quickly, but its answers aren't a quality benchmark.

## Try another build

A model comes in several builds, one per weight format and quantization. List them, then install
a different one:

::::{tab-set}
:sync-group: tool

:::{tab-item} conda
:sync: conda

```bash
conda model search -c modelconda qwen2.5-0.5b
conda model install -n qwen -c modelconda qwen2.5-0.5b --format gguf --quant q8_0
```

The search shows each build's engine, GPU memory floor, and platforms. `--format` and `--quant`
pick the build by name, and conda installs the engine that build needs.
:::

:::{tab-item} pixi
:sync: pixi

```bash
pixi add "qwen2.5-0.5b[build=gguf_q80_*]"
```

pixi selects the build by its build string. `conda model search` lists the build strings.
:::
::::

The next `fetch` or `run` downloads the weights for the new build.

## Next steps

- [Install an application](https://modelconda.github.io/examples/tutorials/first-application/)
  that depends on a model, and [run it with workspace tasks](https://modelconda.github.io/examples/how-to/use-workspaces/).
- `cm` also works in the conda environment without the plugin: `conda activate qwen`, then
  `cm run qwen2.5-0.5b "..."`.
- See every command in [commands and environments](https://modelconda.github.io/conda-model/reference/commands/),
  and more about [pixi](https://modelconda.github.io/conda-model/pixi/).
