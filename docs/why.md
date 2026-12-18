# Why make a model a dependency

If you ship software that needs a specific model, today you also ship instructions: install Ollama,
run `ollama pull X`, match the version, and make sure the daemon is running. That checklist exists
because Ollama isn't a package manager, so there's no way to declare the model as a dependency.
conda-model adds that dependency. Your tool declares the model, and one `conda install` brings the
tool, the model, and a compatible engine for your hardware. The install is refused when the
declared compatibility requirements can't be met. GPU memory checks need the plugin and a GPU that
reports its capacity, and they don't predict every runtime failure.

ModelConda is in an early release. It's for people who distribute or reproduce software that
depends on a model. If you just want to chat with a model on your laptop, `ollama run qwen2.5` does
that well and we don't try to compete with it.

## What's missing without a dependency

Ollama serves a model to a person at a prompt, or to an app over HTTP on localhost. It has no way to
say "package A requires model B", because it isn't a package manager. So when your software needs a
model:

| | With Ollama (instructions in the README) | With conda-model (a dependency) |
|---|---|---|
| Declare the need | prose in your README | `depends: [the-model, a-compatible-engine]` |
| User installs your tool | `pip install yourtool`, without the model | `conda install yourtool`, with the model |
| Get the model | user runs `ollama pull X` by hand | resolved in the same solve |
| Engine | user installs and matches it separately | resolved in the same solve |
| Wrong hardware | found at runtime, if at all | declared requirements checked before installation, capacity checks need the plugin |
| Reproduce on CI | install Ollama, pull, and hope the tag still matches | it's in the lock file |

Speed isn't the issue. Ollama has no dependency to declare, and conda-model adds one.

## A package that depends on a model

`doc-summarizer` is an ordinary conda package. Its recipe declares:

```yaml
requirements:
  run:
    - conda-model-core >=0.2,<0.3
    - qwen2.5-0.5b 1.0.0 gguf_q4km_*
```

One install brings the whole stack:

```console
$ conda install -c modelconda doc-summarizer
The following NEW packages will be INSTALLED:
  doc-summarizer     modelconda::doc-summarizer-2.1.0-py_0
  conda-model-core   modelconda::conda-model-core-0.2.0-py_0
  llamacpp-engine    modelconda::llamacpp-engine-0.3.0-h1
  qwen2.5-0.5b       modelconda::qwen2.5-0.5b-1.0.0-gguf_q4km_74a4da8_1101
  model-format       modelconda::model-format-1.0-gguf_0
  llama.cpp          conda-forge::llama.cpp-13209-...      # the runtime, from conda-forge
```

Your user runs one command they already know, and the model and its engine end up in the same
environment and lock file as the tool.

### It won't install where it can't run

If the model is GPU-only, the tool inherits that requirement. On a machine without an NVIDIA GPU,
the install is refused before anything is installed:

```console
$ conda install "qwen2.5-7b[build=gptq_*]"   # GPTQ → vllm-engine → __cuda / __gpu_mem
LibMambaUnsatisfiableError: nothing provides __cuda >=12 needed by vllm-engine
```

A README can't express that refusal, and Ollama can't enforce it. The solver applies it through a
single `depends` entry.

## Reproducibility

An Ollama model lives outside your environment, so your lock file doesn't record which tag was
pulled. With conda-model, the model package, the engine, and the runtime are pinned in the same lock
file as your other dependencies:

```bash
conda list --explicit > env.lock     # your deps AND the model + engine + runtime, by build hash
conda create -n ci --file env.lock   # CI rebuilds it exactly
```

The same lock file also means the same weights. Each model package pins its weights to an immutable
commit, not a branch, and every file is checked against its SHA-256 digest when it's downloaded. A
file that doesn't match is discarded and never linked into the environment. So a lock file of a few
kilobytes also fixes weights of several gigabytes.

## One runtime instead of two

A developer who needs vLLM's throughput, or a GPU format that Ollama doesn't serve, would otherwise
run two runtimes that each manage CUDA their own way. conda-model keeps every engine, including
llama.cpp and vLLM, in the one solver that already manages their CUDA.

## Refusing instead of falling back

llama.cpp and Ollama quietly run on the CPU when the GPU path isn't available. A CPU fallback that's
40× slower may be fine for experimenting, but not for CI or a latency target. conda-model refuses by
default because that suits the people it's for. That doesn't make refusing the right choice
everywhere.

## Scope

- It's for shipping and reproducing software. For chatting on a laptop, Ollama is the better fit.
- It works best with a curated catalog that offers a few builds per model. conda routinely ships
  artifacts of about 2 GB, but it doesn't mirror every quantization on Hugging Face, because conda
  has no chunk-level deduplication. Xet or OCI registries handle that better.
- It matches and installs, but it doesn't run a fleet. conda has no daemon, no process tracking, and
  no restart after a crash. `conda model serve` hands off to the engine's own server in the
  foreground (Ctrl-C stops it), and isn't a supervised service.

## What works now and what a standard would add

The mechanism works and is tested today with the `conda-model` plugin on stock conda. A standard
that other package managers adopt would make it work the same way everywhere.

With the plugin today:

- A model resolves as a `depends` entry. Format, engine, and hardware requirements refuse a stack
  that can't run before anything is installed.
- Weights are pinned to an immutable commit and checked against their SHA-256 digests when
  downloaded, so the lock file reproduces the exact bytes.
- conda-libmamba-solver 26.7 and newer enforce the plugin's `__gpu_mem` constraint natively. Earlier
  solver releases and the classic solver use the plugin's post-solve compatibility check. Without
  the plugin, pixi and mamba don't report `__gpu_mem`, so the same packages remain installable.

What a standard adopted by the community would add:

- A CEP for fetching weights and for model metadata, so pixi and mamba resolve and fetch models
  natively, without a plugin for the GPU memory check.
- A standard `__gpu_mem` reporter in every client, so the GPU memory constraint works without a
  conda-specific plugin.
- A hosted, curated catalog that serves the weights itself, so air-gapped and enterprise users
  don't depend on a third-party host at run time.

Getting from the first list to the second needs adoption. The packaging convention already works
under conda, mamba, and pixi.

For how the pointer file, solver matching, and the hand-off to the engine work, see
[how it works](https://modelconda.github.io/conda-model/how-it-works/).
