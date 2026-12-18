# modelconda.github.io

The ModelConda website: what ModelConda is, a first tutorial, and the architecture. Each project
publishes its own docs under the same address, for example `modelconda.github.io/conda-model/` from
[modelconda/conda-model](https://github.com/modelconda/conda-model).

```bash
pixi run --locked --environment docs docs
```

The built site is in `docs/_build/dirhtml`. Every push to `main` deploys it to GitHub Pages. The
site moves to `modelconda.org` once that domain points at GitHub Pages.

## Record the terminal demo

The first-model tutorial embeds `demos/recordings/first-model.gif`, recorded from
`demos/first-model.tape` on Apple Silicon. The `demo` environment provides conda, the plugin, and
VHS.

```bash
pixi run --locked --environment demo demos
pixi run --locked --environment demo demo-check
cp demos/generated/first-model.gif demos/recordings/
```

`demos` fills the package and weight caches under `/tmp/modelconda-demos`, then records. The
recording runs real inference, so it needs network access the first time and about 500 MB for the
weights. `demo-check` fails if the transcript in `demos/generated/` shows your user name, home directory or
checkout path. The transcript misses short-lived output, so watch the GIF before copying it.
