FROM node:22-slim

# Tools the agent actually uses when running bash/edits inside the container
RUN apt-get update && apt-get install -y --no-install-recommends \
    git curl ca-certificates ripgrep unzip python3 \
    && rm -rf /var/lib/apt/lists/*

RUN npm install -g opencode-ai

# Non-root user matching typical macOS uid
RUN useradd -m -u 1000 -s /bin/bash dev 2>/dev/null || true
USER 1000
WORKDIR /home/dev

# State lives in volumes (see compose): ~/.local/share/opencode + ~/.config/opencode
EXPOSE 4096
ENTRYPOINT ["opencode"]
CMD ["serve", "--hostname", "0.0.0.0", "--port", "4096"]
