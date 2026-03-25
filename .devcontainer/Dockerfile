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
RUN echo "=== [1/4] System packages + GitHub CLI ===" \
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
    && echo "=== [1/4] Done: gh $(gh --version | head -1) ==="

# ============================================================
# Layer 2: AWS CLI v2 (architecture-aware)
# ============================================================
RUN echo "=== [2/4] AWS CLI v2 ===" \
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
    && echo "=== [2/4] Done: $(aws --version) ==="

# ============================================================
# Layer 3: uv (Astral) - system-wide Python toolchain
# ============================================================
# Installs to /usr/local/bin so all users can call uv directly.
# uv manages Python versions - no need to install Python separately.
RUN echo "=== [3/4] uv + Python ===" \
    && curl -LsSf https://astral.sh/uv/install.sh | UV_INSTALL_DIR=/usr/local/bin sh \
    && UV_PYTHON_INSTALL_DIR=/usr/local/share/uv/python uv python install 3.13 \
    && echo "=== [3/4] Done: $(uv --version) ==="

ENV UV_PYTHON_INSTALL_DIR=/usr/local/share/uv/python

# ============================================================
# Layer 3b: Optional tooling (uncomment what you need per project)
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

RUN echo "=== [4/4] OpenCode + zsh plugins ===" \
    && curl -fsSL https://opencode.ai/install | bash \
    && echo "export PATH=\"/home/vscode/.opencode/bin:\$PATH\"" >> /home/vscode/.bashrc \
    && echo "--- zsh plugins ---" \
    && ZSH_CUSTOM="/home/vscode/.oh-my-zsh/custom" \
    && git clone --depth=1 \
        https://github.com/zsh-users/zsh-autosuggestions \
        "$ZSH_CUSTOM/plugins/zsh-autosuggestions" \
    && git clone --depth=1 \
        https://github.com/zsh-users/zsh-syntax-highlighting \
        "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" \
    && sudo chsh -s /usr/bin/zsh vscode \
    && echo "=== [4/4] Done ==="

ENV PATH="/home/vscode/.opencode/bin:${PATH}"

USER root

WORKDIR /workspace
