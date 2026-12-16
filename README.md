# modelconda.org

The ModelConda website: what ModelConda is, a first tutorial, and the architecture. Each project
publishes its own docs under the same domain, for example `modelconda.org/conda-model/` from
[modelconda/conda-model](https://github.com/modelconda/conda-model).

```bash
pixi run --locked --environment docs docs
```

The built site is in `docs/_build/dirhtml`. The deploy job runs once this repository is public and
Pages is configured for `modelconda.org`.
