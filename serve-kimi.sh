#!/usr/bin/env bash
set -euo pipefail
ROOT="${ROOT:-$HOME/mlx-local-recipes}"
exec "$ROOT/env-stable/bin/mlx_lm.server" \
  --model "${MODEL:-$ROOT/models/Kimi-Linear-48B-A3B-Instruct-4bit}" \
  --trust-remote-code --host "${HOST:-127.0.0.1}" --port "${PORT:-8080}"
