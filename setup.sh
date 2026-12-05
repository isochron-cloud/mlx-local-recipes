#!/usr/bin/env bash
set -euo pipefail

ROOT="${ROOT:-$HOME/mlx-local-recipes}"
MODELS="${MODELS:-$ROOT/models}"
QWEN4_PR_COMMIT="9e1accb772d078c8702a5173b0ba4dfc3d50d030"

command -v uv >/dev/null || brew install uv
mkdir -p "$ROOT" "$MODELS"
cd "$ROOT"

uv venv --python 3.12 env-stable
VIRTUAL_ENV="$ROOT/env-stable" uv pip install mlx-lm tiktoken huggingface_hub

uv venv --python 3.12 env-qwen4
VIRTUAL_ENV="$ROOT/env-qwen4" uv pip install "git+https://github.com/ml-explore/mlx-lm.git@${QWEN4_PR_COMMIT}" tiktoken

if [ "${SKIP_DOWNLOAD:-0}" != 1 ]; then
  "$ROOT/env-stable/bin/hf" download mlx-community/Kimi-Linear-48B-A3B-Instruct-4bit --local-dir "$MODELS/Kimi-Linear-48B-A3B-Instruct-4bit"
  "$ROOT/env-stable/bin/hf" download mlx-community/Qwen4-35B-A3B-6bit --local-dir "$MODELS/Qwen4-35B-A3B-6bit"
fi
echo "Done. Start a model with ./serve-kimi.sh or ./serve-qwen4.sh"
