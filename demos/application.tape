Source demos/_settings.tape
Output demos/generated/application.gif
Require pixi

Hide
Type `eval "$(pixi shell-hook -s bash -e workspace)"`
Enter
Sleep 2s
Type `conda() { command conda "$@" 2>&1 | sed "s|$PWD|<checkout>|g"; }`
Enter
Type `export PS1='$ ' && export CONDA_MODEL_NO_PREFETCH=1 && set -e -o pipefail && export MODEL_PREFIX=$(mktemp -d ./demos/.env/first-model.XXXXXX)`
Enter
Type `conda create -y -p "$MODEL_PREFIX" --solver libmamba --override-channels -c ./channel -c https://repo.anaconda.com/pkgs/main python=3.13`
Enter
Wait+Line@5m /^\$ *$/
Type `export CONDA_MODEL_NO_PREFETCH=1 && export PS1='$ ' && set -e -o pipefail && clear`
Enter
Wait+Line /^\$ *$/
Show

Type "# MODEL_PREFIX selects a fresh Python-only environment"
Enter
Type "# Select a model format, let conda resolve the engine"
Enter
Sleep 500ms
Type@60ms `conda model install -y -p "$MODEL_PREFIX" qwen2.5-0.5b --format gguf --quant q4_k_m --solver libmamba --override-channels -c ./channel -c https://repo.anaconda.com/pkgs/main`
Enter
Wait+Line@5m /^\$ *$/
Sleep 2s

Type "# Inspect installed models and their pointers"
Enter
Type@60ms `conda model list -p "$MODEL_PREFIX"`
Enter
Wait+Line /^\$ *$/
Sleep 2s
Type@60ms `conda model info -p "$MODEL_PREFIX" qwen2.5-0.5b`
Enter
Wait+Line /^\$ *$/
Sleep 3s

Type "# Verify prepared weights, then run real inference"
Enter
Type@60ms `conda model fetch -p "$MODEL_PREFIX" qwen2.5-0.5b`
Enter
Wait+Line@5m /^\$ *$/
Sleep 2s
Type@60ms `conda model run -p "$MODEL_PREFIX" qwen2.5-0.5b "Explain model dependencies in one sentence." 2>&1 | sed "s|$PWD|<checkout>|g"`
Enter
Wait+Line@5m /^\$ *$/
Sleep 4s
