#!/usr/bin/env bash
set -euo pipefail
ROOT="${ROOT:-$HOME/mlx-local-recipes}"
exec "$ROOT/env-qwen4/bin/mlx_lm.server" \
  --model "${MODEL:-$ROOT/models/Qwen4-35B-A3B-6bit}" \
  --host "${HOST:-127.0.0.1}" --port "${PORT:-8081}"
