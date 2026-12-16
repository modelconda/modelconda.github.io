# Your first model

Install a model with `conda model`, inspect its metadata, and run a prompt.
The plugin lives in the conda tooling host. The model, engine, and `conda-model-core`
live in a separate target environment.

{{ application_demo }}

## Prepare the host and channel

This walkthrough uses Apple Silicon and the isolated `workspace` tooling host.
The host installs the editable model plugin from this checkout, not base.
Other native runtime platforms are described in the [package catalog](https://modelconda.org/recipes/packages/).

```bash
pixi run --locked -e package build-channel
pixi shell --locked -e workspace
```

Run from the repository root.

The recording uses a fresh Python-only target selected by `$MODEL_PREFIX`.
The commands below use a fixed example path. Recording preparation downloads the
weights ahead of time, so the visible `fetch` verifies cached files. The install
step adds the model and engine to the fresh target.

## Create the target environment

```bash
conda create -y -p ./demos/.env/model --solver libmamba \
  --override-channels -c ./channel -c https://repo.anaconda.com/pkgs/main python=3.13
```

## Install the model and its engine

```bash
conda model install -y -p ./demos/.env/model qwen2.5-0.5b \
  --format gguf --quant q4_k_m --solver libmamba \
  --override-channels -c ./channel -c https://repo.anaconda.com/pkgs/main
```

Choose the model format and quantization. Its package pulls in
`llamacpp-engine` and llama.cpp. The
[architecture graph](../explanation/architecture.md#the-package-graph) explains
those dependency edges.

Weights are lazy by default: installation adds the pointer, and weights download on first use
or with the explicit `fetch` below. With the plugin, only `CONDA_MODEL_PREFETCH=1` opts into
install-time prefetch; unset or any other value leaves it off. Conda offline mode skips prefetch
even with opt-in, and prefetch failures never abort installation.

## Inspect and verify

```bash
conda model list -p ./demos/.env/model
conda model info -p ./demos/.env/model qwen2.5-0.5b
conda model fetch -p ./demos/.env/model qwen2.5-0.5b
```

`info` describes the installed pointer. `fetch` verifies the declared size and
SHA-256 before making bytes available for inference. The normal model package
does not contain the **491 MB** GGUF file.

## Run a prompt

```bash
conda model run -p ./demos/.env/model qwen2.5-0.5b \
  "Explain why an application might declare its model as a dependency in one sentence."
```

Llama.cpp generates the response. This tiny model lets you try the workflow,
but does not provide a quality benchmark. The native runtime may also print its
banner and timing information.

Next, [install an application](https://modelconda.org/examples/tutorials/first-application/) that declares the model
for you, then [run it with workspace tasks](https://modelconda.org/examples/how-to/use-workspaces/).
For exact command forms and the plugin-free `cm` alternative, see
[commands and environments](https://modelconda.org/conda-model/reference/commands/).
