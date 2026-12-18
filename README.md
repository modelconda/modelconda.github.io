# modelconda.github.io

The ModelConda website: what ModelConda is, a first tutorial, and the architecture. Each project
publishes its own docs under the same address, for example `modelconda.github.io/conda-model/` from
[modelconda/conda-model](https://github.com/modelconda/conda-model).

```bash
pixi run --locked --environment docs docs
```

The built site is in `docs/_build/dirhtml`. Every push to `main` deploys it to GitHub Pages. The
site moves to `modelconda.org` once that domain points at GitHub Pages.
