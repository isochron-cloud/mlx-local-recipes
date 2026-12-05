#!/usr/bin/env bash
set -euo pipefail
ROOT="${ROOT:-$HOME/mlx-local-recipes}"
case "${QWEN4_BUILD:-6bit}" in
  6bit) DEFAULT="$ROOT/models/Qwen4-35B-A3B-6bit" ;;
  4bit-text) DEFAULT="$ROOT/models/Qwen4-35B-A3B-4bit-text" ;;
  *) echo "QWEN4_BUILD must be 6bit or 4bit-text" >&2; exit 1 ;;
esac
exec "$ROOT/env-qwen4/bin/mlx_lm.server" \
  --model "${MODEL:-$DEFAULT}" \
  --host "${HOST:-127.0.0.1}" --port "${PORT:-8081}"
