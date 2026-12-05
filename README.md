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

- Apple Silicon Mac. Kimi Linear alone fits in 48 GB of memory. Qwen4 needs 64 GB with the 4-bit build, or 96 GB or more with the 6-bit build. Both models at once want 96 GB or more.
- [Homebrew](https://brew.sh) (used to install [`uv`](https://github.com/astral-sh/uv) if it is missing).
- About 75 GB of free disk for both models.

## Which Qwen4 build

| Your Mac's memory | Use | Download |
|---|---|---|
| 96 GB or more | 6-bit (default) | 46 GB |
| 64 GB | 4-bit, text only | 31 GB |

On a 64 GB Mac, macOS lets the GPU use only about 48 GB by default, so the 6-bit build plus its working memory spills into swap and slows to a crawl. The 4-bit text-only build ([mlx-community/Qwen4-35B-A3B-4bit-text](https://huggingface.co/mlx-community/Qwen4-35B-A3B-4bit-text)) leaves room: in one run it peaked at 31.5 GB of memory and generated 600 tokens at 80 tok/s (`mlx_lm.generate`, measured 2026-12-05 on the 128 GB MacBook Pro, not on a 64 GB machine). It drops image input and trades some quality for size; we have not measured its quality.

## Run it

```
./setup.sh
```

On a 64 GB Mac, use the smaller build for both setup and serving:

```
QWEN4_BUILD=4bit-text ./setup.sh
```

```
QWEN4_BUILD=4bit-text ./serve-qwen4.sh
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
