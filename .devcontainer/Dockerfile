# ============================================================
# Golden Devcontainer - Base Image
# ============================================================
# Debian 12 (Bookworm) - latest stable LTS.
# Swap to python:3.13-bookworm if you need Python baked in,
# or node:22-bookworm for Node-first projects.
FROM mcr.microsoft.com/devcontainers/base:debian-12

ARG DEBIAN_FRONTEND=noninteractive

# ============================================================
# Layer 1: System packages + GitHub CLI
# ============================================================
RUN echo "=== [1/5] System packages + GitHub CLI ===" \
    && apt-get update \
    && apt-get -y install --no-install-recommends \
        git \
        curl \
        ca-certificates \
        unzip \
        make \
        xclip \
        xsel \
        iputils-ping \
        fzf \
        bat \
        ripgrep \
        fd-find \
        jq \
        htop \
        # Uncomment if you need clipboard forwarding in GUI-less containers:
        # xvfb \
    && echo "--- GitHub CLI ---" \
    && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
        | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
        > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update \
    && apt-get -y install --no-install-recommends gh \
    && apt-get clean -y && rm -rf /var/lib/apt/lists/* \
    && echo "=== [1/5] Done: gh $(gh --version | head -1) ==="

# ============================================================
# Layer 1b: Binary tools not in Debian 12 apt
# ============================================================
# zoxide: apt version (0.4.3) too old - init API changed in 0.5+
# eza: not in Debian 12 at all, added in Debian 13
RUN echo "=== [1b/5] zoxide + eza ===" \
    && ARCH=$(uname -m) \
    && case "$ARCH" in \
        aarch64|arm64) BIN_ARCH="aarch64" ;; \
        x86_64)        BIN_ARCH="x86_64" ;; \
        *)             echo "Unsupported arch: $ARCH" && exit 1 ;; \
    esac \
    && echo "--- zoxide ---" \
    && ZOXIDE_VER="$(curl -fsSL https://api.github.com/repos/ajeetdsouza/zoxide/releases/latest | grep '"tag_name"' | cut -d'"' -f4 | sed 's/^v//')" \
    && curl -fsSL "https://github.com/ajeetdsouza/zoxide/releases/download/v${ZOXIDE_VER}/zoxide-${ZOXIDE_VER}-${BIN_ARCH}-unknown-linux-musl.tar.gz" \
        | tar -xz -C /tmp \
    && mv /tmp/zoxide /usr/local/bin/zoxide \
    && chmod +x /usr/local/bin/zoxide \
    && echo "--- eza ---" \
    && curl -fsSL "https://github.com/eza-community/eza/releases/latest/download/eza_${BIN_ARCH}-unknown-linux-gnu.tar.gz" \
        | tar -xz -C /tmp \
    && mv /tmp/eza /usr/local/bin/eza \
    && chmod +x /usr/local/bin/eza \
    && echo "=== [1b/5] Done: zoxide $(zoxide --version), eza $(eza --version | head -1) ==="

# ============================================================
# Layer 2: AWS CLI v2 (architecture-aware)
# ============================================================
RUN echo "=== [2/5] AWS CLI v2 ===" \
    && ARCH=$(uname -m) \
    && case "$ARCH" in \
        aarch64|arm64) AWS_ARCH="aarch64" ;; \
        x86_64)        AWS_ARCH="x86_64" ;; \
        *)             echo "Unsupported arch: $ARCH" && exit 1 ;; \
    esac \
    && curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${AWS_ARCH}.zip" -o /tmp/awscliv2.zip \
    && unzip -q /tmp/awscliv2.zip -d /tmp \
    && /tmp/aws/install \
    && rm -rf /tmp/awscliv2.zip /tmp/aws \
    && echo "=== [2/5] Done: $(aws --version) ==="

# ============================================================
# Layer 3: uv (Astral) - system-wide Python toolchain
# ============================================================
# Installs uv to /usr/local/bin so all users can call it directly.
# --default installs the latest stable Python and registers it as the
# system python3/python via shims in UV_PYTHON_BIN_DIR.
# The find+ln creates /usr/local/bin/python3 pointing at the real binary
# so it works even without uv's shim machinery on PATH.
RUN echo "=== [3/5] uv + Python ===" \
    && curl -LsSf https://astral.sh/uv/install.sh | UV_INSTALL_DIR=/usr/local/bin sh \
    && UV_PYTHON_INSTALL_DIR=/usr/local/share/uv/python uv python install --default \
    && PYTHON_BIN="$(find /usr/local/share/uv/python -path '*/bin/python3.[0-9]*' -not -name '*-config' -type f | sort -V | tail -1)" \
    && ln -sf "$PYTHON_BIN" /usr/local/bin/python3 \
    && ln -sf "$PYTHON_BIN" /usr/local/bin/python \
    && echo "=== [3/5] Done: $(uv --version), $(python3 --version) ==="

ENV UV_PYTHON_INSTALL_DIR=/usr/local/share/uv/python

# ============================================================
# Layer 3b: uv tools - system-wide CLI tools via Python
# ============================================================
# UV_TOOL_BIN_DIR puts executables in /usr/local/bin for all users.
# thefuck uses --python 3.11: it imports `imp` (removed in 3.12)
# and `distutils` (removed in 3.14), so 3.11 is the last compatible version.
RUN echo "=== [3b/5] uv tools ===" \
    && UV_TOOL_BIN_DIR=/usr/local/bin \
       UV_TOOL_DIR=/usr/local/share/uv/tools \
       uv tool install tldr \
    && UV_TOOL_BIN_DIR=/usr/local/bin \
       UV_TOOL_DIR=/usr/local/share/uv/tools \
       uv tool install thefuck --python 3.11 \
    && tldr --update \
    && echo "=== [3b/5] Done: tldr $(tldr --version), thefuck $(thefuck --version | head -1) ==="

ENV UV_TOOL_BIN_DIR=/usr/local/bin \
    UV_TOOL_DIR=/usr/local/share/uv/tools

# ============================================================
# Optional tooling (uncomment what you need per project)
# ============================================================

# --- Node.js LTS ---
# RUN curl -fsSL https://deb.nodesource.com/setup_lts.x | bash - \
#     && apt-get install -y --no-install-recommends nodejs \
#     && rm -rf /var/lib/apt/lists/*

# --- AWS CDK ---
# RUN npm install -g aws-cdk

# --- Pulumi ---
# RUN curl -fsSL https://get.pulumi.com | sh -s -- --install-root /usr/local

# --- Go ---
# (prefer devcontainer feature: ghcr.io/devcontainers/features/go:1)

# --- Rust ---
# (prefer devcontainer feature: ghcr.io/devcontainers/features/rust:1)

# ============================================================
# Layer 4: OpenCode + zsh plugins (as vscode user)
# ============================================================
# OpenCode installs to $HOME, so must run as vscode.
# zsh plugins cloned here so setup.sh is a no-op on cache hits.
USER vscode

RUN echo "=== [4/5] OpenCode + atuin + zsh plugins ===" \
    && curl -fsSL https://opencode.ai/install | bash \
    && echo "export PATH=\"/home/vscode/.opencode/bin:\$PATH\"" >> /home/vscode/.bashrc \
    && echo "--- atuin ---" \
    && curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | sh -s -- --non-interactive \
    && echo "--- zsh plugins ---" \
    && ZSH_CUSTOM="/home/vscode/.oh-my-zsh/custom" \
    && git clone --depth=1 \
        https://github.com/zsh-users/zsh-autosuggestions \
        "$ZSH_CUSTOM/plugins/zsh-autosuggestions" \
    && git clone --depth=1 \
        https://github.com/zsh-users/zsh-syntax-highlighting \
        "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" \
    && sudo chsh -s /usr/bin/zsh vscode \
    && echo "=== [4/5] Done ==="

ENV PATH="/home/vscode/.opencode/bin:/home/vscode/.atuin/bin:${PATH}"

USER root

WORKDIR /workspace
