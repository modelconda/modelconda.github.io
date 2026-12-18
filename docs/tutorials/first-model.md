# Your first model

Install a model with `conda model`, look at what it installed, and run a prompt.

{{ first_model_demo }}

## Before you start

You need conda 25.5 or newer. If you don't have conda yet, install
[Miniforge](https://conda-forge.org/download/). The packages run on Linux (x86-64 and ARM64),
Windows (x86-64), and macOS on Apple Silicon.

The model in this tutorial, Qwen 2.5 0.5B, downloads **491 MB** of weights on first use.

The packages come from the `modelconda` channel, which is built against conda-forge.
`--override-channels` keeps other channels, such as defaults, out of the environment.

## Install the plugin

The `conda model` commands come from the `conda-model` plugin. Install it into your base
environment, where conda runs:

```bash
conda install -n base --override-channels -c modelconda -c conda-forge conda-model
```

## Install the model

Create an environment for the model, then install the model into it:

```bash
conda create -n qwen --override-channels -c modelconda -c conda-forge python=3.13
conda model install -n qwen qwen2.5-0.5b --format gguf --quant q4_k_m \
  --override-channels -c modelconda -c conda-forge
```

`--format` and `--quant` pick the GGUF build with Q4_K_M quantization. The model package depends
on `llamacpp-engine`, which brings in llama.cpp, so conda installs the engine and its runtime in
the same step. The [architecture graph](../explanation/architecture.md#the-package-graph) shows
those dependencies.

## Look at what you installed

```bash
conda model list -n qwen
conda model info -n qwen qwen2.5-0.5b
```

The model package contains a small pointer file, not the weights. `info` shows what the pointer
names: the files, their sizes and SHA-256 digests, and the engine.

## Download the weights

```bash
conda model fetch -n qwen qwen2.5-0.5b
```

`fetch` downloads the weights and checks them against the sizes and digests in the pointer. If you
skip this step, `run` downloads them on first use.

## Run a prompt

```bash
conda model run -n qwen qwen2.5-0.5b \
  "Explain why an application might declare its model as a dependency in one sentence."
```

llama.cpp generates the answer, and it may also print its own startup and timing output. The model
is small enough to try the workflow quickly, but its answers aren't a quality benchmark.

## Next steps

- [Install an application](https://modelconda.github.io/examples/tutorials/first-application/)
  that depends on a model, and [run it with workspace tasks](https://modelconda.github.io/examples/how-to/use-workspaces/).
- Run the model without the plugin: `conda activate qwen`, then
  `cm run qwen2.5-0.5b "..."`. `cm` comes with the model and also works under
  [pixi](https://modelconda.github.io/conda-model/pixi/).
- See every command in [commands and environments](https://modelconda.github.io/conda-model/reference/commands/).
