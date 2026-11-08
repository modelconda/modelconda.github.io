# Why make a model a dependency

**Short version:** if you ship software that needs a specific model, today you ship a README:
"also install Ollama, also run `ollama pull X`, also match the version, also make sure the daemon's
up." That out-of-band checklist exists because Ollama isn't a package manager, so there's no
dependency edge to draw. conda-model draws that edge. Your tool declares the model, and one
`conda install` brings the tool, the model, and a compatible engine, matched to your hardware,
refused when declared compatibility requirements cannot be satisfied. VRAM checks
require the plugin and reported capacity, and do not predict every runtime failure.

This is a POC. It's aimed at people who **distribute or reproduce** software that depends on a model,
not at someone who just wants to chat with a model on their laptop. `ollama run qwen2.5` wins that
job and we don't try to beat it.

## The friction, precisely

Ollama serves a model to a human at a prompt, or to an app over localhost HTTP. It has no notion of
"package A requires model B," because it isn't a package manager. So when your distributable needs a
model:

|                        | With Ollama (README choreography)     | With conda-model (a dependency)          |
|------------------------|---------------------------------------|------------------------------------------|
| Declare the need       | prose in your README                  | `depends: [the-model, a-compatible-engine]` |
| User installs your tool| `pip install yourtool` — no model     | `conda install yourtool` — model included |
| Get the model          | user runs `ollama pull X` by hand     | resolved in the same solve               |
| Engine                 | user installs/matches it separately   | resolved in the same solve               |
| Wrong hardware         | discovers at runtime, if ever         | declared requirements checked before installation, capacity checks need the plugin |
| Reproduce on CI        | install Ollama + pull + hope tag matches | it's in the lockfile                  |

The gap isn't that Ollama is slow. It's that the dependency edge **doesn't exist** in Ollama at all.
Drawing that edge is the entire point.

## The hero: a package that depends on a model

`doc-summarizer` is an ordinary conda package. Its recipe declares:

```yaml
requirements:
  run:
    - conda-model-runtime 0.1.0 py_13
    - qwen2.5-0.5b 1.0.0 gguf_q4km_*
```

One install brings the whole stack:

```console
$ conda install doc-summarizer
The following NEW packages will be INSTALLED:
  doc-summarizer     ::doc-summarizer-2.1.0
  conda-model-runtime ::conda-model-runtime-0.1.0
  llamacpp-engine    ::llamacpp-engine-0.3.0
  qwen2.5-0.5b  ::qwen2.5-0.5b-1.0.0
  llama.cpp          pkgs/main::llama.cpp-...      # the real runtime, from defaults
```

Your user typed one command they already know. The model and its engine are now in the same
environment and lockfile as the tool. It is plain `conda install`. The model is a dependency.

### It won't install where it can't run

Make the model a GPU-only one, and the tool inherits that constraint transitively. On a machine with
no NVIDIA GPU, the whole thing is refused **before anything installs**:

```console
$ conda install "qwen2.5-7b[build=gptq_*]"   # GPTQ → vllm-engine → __cuda / __gpu_mem
LibMambaUnsatisfiableError: nothing provides __cuda >=12 needed by vllm-engine
```

A README cannot express or Ollama enforce a refusal to install on hardware that cannot run a
distributable. The solver applies that refusal transitively from a single `depends` edge.

## Two more wins

**Reproducibility.** The Ollama model lives *outside* your environment, so your lockfile is silent on
which mutable tag was pulled. With conda-model the model package, engine, and runtime are pinned in
the same lockfile as your deps:

```bash
conda list --explicit > env.lock     # your deps AND the model + engine + runtime, by build hash
conda create -n ci --file env.lock   # CI rebuilds it exactly
```

And "the same lockfile" means "the same weights," not just the same package metadata. Each model
package pins its weights to an **immutable commit** (not a mutable branch), and every file is
**verified by SHA-256 on fetch** — a mismatch is discarded, never linked into the env. So the
kilobyte lockfile transitively fixes the multi-gigabyte weights too.

**No two-runtime problem.** A developer who needs vLLM throughput or a GPU format Ollama does not
serve would run two runtimes with two CUDA-management paths side by side.
conda-model keeps every engine, including llama.cpp and vLLM, inside the one solver that already manages
their CUDA.

## The choice: refuse, don't silently fall back

llama.cpp/Ollama quietly run on CPU when the GPU path is unavailable. A 40×-slower silent CPU fallback
may suit a tinkerer but is unsuitable for CI or a latency SLA. conda-model defaults to **refusing**
because that suits its intended user. It is not a claim that refusal is universally better.

## Honest scope

- **For shipping and reproducing**, rather than interactive personal use. For chatting on a laptop,
  Ollama is the better fit.
- **Best for a governed, curated catalog:** a few blessed variants per model. conda routinely ships ~2 GB
  artifacts. It does not mirror all of Hugging Face's quant zoo because conda has no chunk-level dedup
  (use Xet/OCI for that).
- **It matches and installs; it does not operate a fleet.** conda owns no daemon, no PID tracking,
  no restart-on-crash. `conda model serve` is a thin foreground hand-off to the engine's own server
  (Ctrl-C stops it), not a supervised service.

## What this is today, and what the standard makes it

The mechanism is real and tested now with the `conda-model-plugin` on stock conda. A small standard
adopted by other managers would broaden it from "conda plus a plugin" to "an ecosystem primitive."
Two horizons, kept separate so the claim stays honest:

**Today, with the plugin (built and tested):**
- A model resolves as a `depends` edge. Format, engine, and hardware gates refuse an unrunnable stack
  before installation.
- Weights pin to an immutable commit and are SHA-256-verified on fetch, so the lockfile reproduces
  the exact bytes.
- Conda-libmamba-solver 26.7 and newer enforce the plugin's `__gpu_mem` constraint natively. Earlier
  solver releases and the classic solver use the plugin's post-solve compatibility check. Without
  the plugin, pixi and mamba do not report `__gpu_mem`, so the same packages remain installable.

**What community adoption of the standard adds:** see the [tech tree](tech-tree.md) for the full
tier list:
- **A CEP for standard weight-fetch + model metadata**, so pixi and mamba resolve and fetch models
  natively, with no per-manager CLI shim or plugin required for the VRAM gate.
- **A standard `__gpu_mem` reporter across clients**, making the existing declarative VRAM constraint
  available without a conda-specific plugin.
- **A hosted, governed catalog** (`anaconda-models`) that serves weights end to end, closing the
  runtime dependency on a third-party host for air-gapped and enterprise use.

The path from the first list to the second is adoption. The packaging convention already works under
conda, mamba, and pixi.

For the mechanics of the pointer file, solver matching, and run handoff, see
[how-it-works.md](how-it-works.md).
