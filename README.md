# opencode-docker

Run [opencode](https://opencode.ai) sandboxed in Docker: the TUI runs in your terminal, but every file edit and bash command executes inside a per-project container. Local models via Ollama on the host.

```
you: cd ~/Projects/myapp && oc
         |
         +-> docker compose up   (container "opencode-myapp", deterministic port)
         |       - opencode serve, project mounted at identical path
         |       - host.docker.internal -> Ollama on host
         +-> opencode attach http://127.0.0.1:<port>   (TUI only, nothing runs locally)
```

## Why

- Blast radius: agent bash/edits are confined to the container + the mounted project dir
- Same absolute path inside and outside the container, so every path in the TUI is real
- Per-project containers with deterministic ports (4100-4999 hashed from path) run side by side
- Sessions/auth persist in named volumes across rebuilds

## Setup

Requires Docker and a native `opencode` install (used only as the attach client).

```bash
git clone https://github.com/nikhilakjoshi/opencode-docker
cd opencode-docker
docker build -t opencode-sandbox .
ln -s "$PWD/oc" /usr/local/bin/oc
```

For local models, run Ollama on the host (`ollama serve`) and copy `opencode.json` into your project root (or into the config volume once). It points opencode at `host.docker.internal:11434/v1` — note the `/v1` OpenAI-compatible endpoint, not Ollama's native API.

## Use

```bash
cd ~/Projects/anything
oc        # start (or reuse) this project's container, attach TUI
oc down   # stop it
```

## Notes

- `permission.edit/bash = allow` in `opencode.json` is deliberate: "ask" permissions can hang under serve+attach (upstream issue), and the container is the guardrail
- Server binds to 127.0.0.1 only. If you ever expose it, set `OPENCODE_SERVER_PASSWORD`
- Image is built for the host arch; add `--platform linux/amd64` for x86 servers
