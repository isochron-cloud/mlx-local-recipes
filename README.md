# Qwen4-35B-A3B and Kimi Linear 48B on a Mac, with MLX

Two new open models, running locally on Apple Silicon through `mlx_lm.server`, each behind an OpenAI-compatible API.

| Model | Released | Size on disk | Speed on a 16-inch MacBook Pro, M5 Max, 128 GB |
|---|---|---|---|
| [Qwen4-35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B), 6-bit | 2026-12-03 | 46 GB | 0.9 s to first token, 60 tok/s |
| [Kimi-Linear-48B-A3B-Instruct](https://huggingface.co/moonshotai/Kimi-Linear-48B-A3B-Instruct), 4-bit | 2025-10-30 | 28 GB | 3.7 s to first token, 121 tok/s |

Speeds are from one run each of `bench.py`, a request capped at 600 tokens, both models loaded at the same time, measured 2026-12-05 on macOS Golden Gate 27.2.1. Your numbers will vary.

## Why it needs a recipe

- **Qwen4** uses a new architecture (`qwen4_moe`) that the released `mlx-lm` (0.32.2) does not support yet. It runs on the `mlx-lm` build from [ml-explore/mlx-lm#2141](https://github.com/ml-explore/mlx-lm/pull/2141), which the [mlx-community conversion](https://huggingface.co/mlx-community/Qwen4-35B-A3B-6bit) was made with. `setup.sh` pins that build to a fixed commit, in its own environment.
- **Kimi Linear**'s tokenizer needs `tiktoken`, which some bundled engines cannot load. A plain `mlx-lm` environment with `tiktoken` added works.

Two separate environments keep the pre-release build away from the stable one.

## Requirements

- Apple Silicon Mac. Kimi Linear alone fits in 48 GB of memory, Qwen4 at 6-bit wants 64 GB or more, and both at once want about 96 GB or more.
- [Homebrew](https://brew.sh) (used to install [`uv`](https://github.com/astral-sh/uv) if it is missing).
- About 75 GB of free disk for both models.

## Run it

```
./setup.sh
```

```
./serve-qwen4.sh
```

```
./serve-kimi.sh
```

Qwen4 listens on port 8081 and Kimi Linear on 8080, both on `127.0.0.1` by default. Set `HOST`, `PORT`, `ROOT` or `MODEL` to change that. `SKIP_DOWNLOAD=1 ./setup.sh` builds only the environments.

Try it:

```
curl -s http://127.0.0.1:8081/v1/chat/completions -H "Content-Type: application/json" -d '{"messages":[{"role":"user","content":"Hello"}],"max_tokens":100}'
```

Measure it:

```
python3 bench.py 8081 qwen4
```

## Notes

- Qwen4 is a reasoning model: short token budgets go mostly to its thinking before the answer.
- Qwen4's n-gram embedding (about 20B parameters) is looked up a few rows per token, so it adds memory but little per-token work.
- The servers have no authentication. Keep them on localhost or a private network.
- When `mlx-lm` releases Qwen4 support, drop the pinned build and use one environment.

## Licenses

The scripts here are MIT. The models carry their own licenses: Qwen4-35B-A3B is Apache 2.0 and Kimi-Linear-48B-A3B is MIT. `mlx-lm` is MIT.

From [Isochron](https://isochron.cloud). We serve LLMs on FPGAs and choose models by how many bytes they read per token, which is why small-active-parameter models like these interest us.
