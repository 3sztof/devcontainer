#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---------------------------------------------------------------------------
# opencode - install if not already present (Dockerfile bakes it in, but
# postCreateCommand runs after image build so this is a safety net for
# containers started from a remote base or cached image without opencode).
# ---------------------------------------------------------------------------
echo "--- opencode ---"
OPENCODE_BIN="$HOME/.opencode/bin"
if ! command -v opencode &>/dev/null && [ ! -x "$OPENCODE_BIN/opencode" ]; then
    curl -fsSL https://opencode.ai/install | bash
    if ! grep -qF "$OPENCODE_BIN" "$HOME/.bashrc" 2>/dev/null; then
        echo "export PATH=\"$OPENCODE_BIN:\$PATH\"" >> "$HOME/.bashrc"
    fi
fi

OPENCODE_CONFIG_DIR="$HOME/.config/opencode"
mkdir -p "$OPENCODE_CONFIG_DIR/skills"

if [ ! -f "$OPENCODE_CONFIG_DIR/AGENTS.md" ]; then
    cp "$SCRIPT_DIR/opencode/AGENTS.md" "$OPENCODE_CONFIG_DIR/AGENTS.md"
    echo "  wrote AGENTS.md"
fi

for skill_dir in "$SCRIPT_DIR/opencode/skills"/*/; do
    skill_name="$(basename "$skill_dir")"
    target_dir="$OPENCODE_CONFIG_DIR/skills/$skill_name"
    if [ ! -d "$target_dir" ]; then
        cp -r "$skill_dir" "$target_dir"
        echo "  installed skill: $skill_name"
    fi
done

# ---------------------------------------------------------------------------
# zsh - deploy .zshrc (always overwrite to pick up any updates from repo)
# The Dockerfile clones the plugins; this copies the config on top.
# ---------------------------------------------------------------------------
echo "--- zsh ---"
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    if [ ! -d "$ZSH_CUSTOM/plugins/$plugin" ]; then
        git clone --depth=1 "https://github.com/zsh-users/$plugin" \
            "$ZSH_CUSTOM/plugins/$plugin"
        echo "  cloned: $plugin"
    fi
done

cp "$SCRIPT_DIR/zshrc" "$HOME/.zshrc"
echo "  wrote ~/.zshrc"

CURRENT_USER="$(id -un)"
CURRENT_SHELL="$(getent passwd "$CURRENT_USER" | cut -d: -f7)"
if [ "$CURRENT_SHELL" != "/usr/bin/zsh" ]; then
    sudo chsh -s /usr/bin/zsh "$CURRENT_USER"
    echo "  default shell -> zsh"
fi

# ---------------------------------------------------------------------------
# git - safe directory (needed when repo is mounted from host)
# ---------------------------------------------------------------------------
git config --global --add safe.directory "${containerWorkspaceFolder:-/workspace}" 2>/dev/null || true

# ---------------------------------------------------------------------------
# Project-specific setup - add steps below this line
# ---------------------------------------------------------------------------
# Example: Python project with uv
#   uv sync --all-extras
#   uv run pre-commit install
#
# Example: Node project
#   npm install
# ---------------------------------------------------------------------------

cat <<'EOF'

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  devcontainer ready
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  1. Configure OpenCode:   opencode   (then /connect)
  2. Authenticate GitHub:  gh auth login
  3. Configure AWS:        aws configure  (or mount ~/.aws from host)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
EOF
