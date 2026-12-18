Source demos/_settings.tape
Output demos/generated/first-model.gif
Output demos/generated/first-model.txt
Require pixi

Hide
Type `eval "$(pixi shell-hook --locked -s bash -e demo)"`
Enter
Sleep 2s
Type `conda() { command conda "$@" 2>&1 | sed -e "s|$(pwd -P)|<checkout>|g" -e "s|$PWD|<checkout>|g" -e "s|$HOME|~|g"; }`
Enter
Type `export PS1='$ ' && set -e -o pipefail && export MODEL_PREFIX="$DEMO_ROOT/first-model" && rm -rf "$MODEL_PREFIX"`
Enter
Type `conda create -y -p "$MODEL_PREFIX" --override-channels -c modelconda -c conda-forge python=3.13`
Enter
Wait+Line@5m /^\$ *$/
Type `clear`
Enter
Wait+Line /^\$ *$/
Show

Type "# MODEL_PREFIX selects a fresh Python-only environment"
Enter
Type "# Select a model format, let conda resolve the engine"
Enter
Sleep 500ms
Type@60ms `conda model install -y -p "$MODEL_PREFIX" qwen2.5-0.5b --format gguf --quant q4_k_m --override-channels -c modelconda -c conda-forge`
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

Type "# Verify the weights, then run real inference"
Enter
Type@60ms `conda model fetch -p "$MODEL_PREFIX" qwen2.5-0.5b`
Enter
Wait+Line@5m /^\$ *$/
Sleep 2s
Type@60ms `conda model run -p "$MODEL_PREFIX" qwen2.5-0.5b "Explain why an application might declare its model as a dependency in one sentence."`
Enter
Wait+Line@5m /^\$ *$/
Sleep 4s
