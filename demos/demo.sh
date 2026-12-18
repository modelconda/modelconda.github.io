#!/usr/bin/env bash
# Prepares and checks the terminal recording. Run it through `pixi run --locked -e demo`.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

case "${1:-}" in
    prepare|check) ;;
    *) printf 'usage: bash demos/demo.sh prepare|check\n' >&2; exit 2 ;;
esac
if [[ -z "${DEMO_ROOT:-}" ]] || ! command -v conda >/dev/null; then
    printf 'Run this through pixi: pixi run --locked -e demo demo-%s\n' "$1" >&2
    exit 1
fi

case "$1" in
    prepare)
        # Fill the package and weight caches, so the recording shows cached installs and a
        # fetch that only verifies the weights.
        channels=(--override-channels -c modelconda -c conda-forge)
        rm -rf "$DEMO_ROOT/warm"
        conda create -y -p "$DEMO_ROOT/warm" "${channels[@]}" python=3.13
        conda model install -y -p "$DEMO_ROOT/warm" qwen2.5-0.5b --format gguf \
            --quant q4_k_m "${channels[@]}"
        conda model fetch -p "$DEMO_ROOT/warm" qwen2.5-0.5b
        ;;
    check)
        # The transcripts must not show the recording machine's paths or user name. VHS writes
        # them from fewer frames than the GIFs, so also watch each GIF before copying it.
        if grep -rIl -e "$HOME" -e "$(id -un)" -e "$PWD" -e "$(pwd -P)" demos/generated; then
            printf 'These transcripts show a local path or user name. Fix the tape and record again.\n' >&2
            exit 1
        fi
        printf 'The transcripts show no local path or user name.\n'
        ;;
esac
