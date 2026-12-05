"""Time to first token and streaming decode rate against an OpenAI-compatible server.

Usage: python3 bench.py [port] [label]
"""
import json
import sys
import time
import urllib.request

port = sys.argv[1] if len(sys.argv) > 1 else "8080"
label = sys.argv[2] if len(sys.argv) > 2 else f"port {port}"
body = {
    "messages": [{"role": "user", "content": "Write a detailed 500-word explanation of how HBM memory works on an FPGA accelerator card."}],
    "max_tokens": 600,
    "temperature": 0,
    "stream": True,
}
req = urllib.request.Request(
    f"http://localhost:{port}/v1/chat/completions",
    data=json.dumps(body).encode(),
    headers={"Content-Type": "application/json"},
)
t0 = time.time()
first = None
n = 0
with urllib.request.urlopen(req, timeout=600) as r:
    for raw in r:
        line = raw.decode().strip()
        if not line.startswith("data:") or line.endswith("[DONE]"):
            continue
        delta = json.loads(line[5:])["choices"][0].get("delta", {})
        if delta.get("content") or delta.get("reasoning") or delta.get("reasoning_content"):
            n += 1
            if first is None:
                first = time.time()
t1 = time.time()
print(f"{label}: first token {first - t0:.2f} s, {n} tokens, decode {(n - 1) / (t1 - first):.1f} tok/s")
