# devcontainer

Golden devcontainer reference for starting new projects. Clone this, copy `.devcontainer/` into your project, uncomment what you need.

## What's included

**Always on:**
- Debian 12 (Bookworm) base
- AWS CLI v2 (arch-aware: x86_64 + arm64)
- GitHub CLI (`gh`)
- `uv` + Python 3.13 (system-wide, accessible to all users)
- OpenCode (installed as `vscode` user, `~/.opencode/bin` on PATH)
- zsh + oh-my-zsh + `zsh-autosuggestions` + `zsh-syntax-highlighting`
- `~/.aws` bind-mounted from host

**OpenCode config (deployed by `setup.sh`):**
- `AGENTS.md` - engineering principles system prompt
- Skills: `git-commit`, `commit-approval`, `aws-safe-ops`, `semantic-versioning`
- MCP: `awslabs.aws-documentation-mcp-server` (enabled), `awslabs.cdk-mcp-server` (disabled)

**Commented out for reference** (uncomment in `Dockerfile` / `devcontainer.json`):
- Node.js LTS
- AWS CDK
- Pulumi
- Go / Rust (via devcontainer features)
- Docker-in-Docker
- Extra VS Code extensions (Amazon Q, boto3-ide, night-owl, etc.)

## Structure

```
.devcontainer/
├── Dockerfile                       # layered image build
├── devcontainer.json                # VS Code / devcontainer integration
├── setup.sh                         # postCreateCommand (idempotent)
├── zshrc                            # oh-my-zsh config deployed to ~/.zshrc
└── opencode/
    ├── opencode.json                # MCP server config
    ├── AGENTS.md                    # engineering principles
    └── skills/
        ├── git-commit/SKILL.md
        ├── commit-approval/SKILL.md
        ├── aws-safe-ops/SKILL.md
        └── semantic-versioning/SKILL.md
```

## Using this as a template

1. Copy `.devcontainer/` into your project
2. Rename the container in `devcontainer.json` (`"name": "your-project"`)
3. Uncomment tooling in `Dockerfile` you need (Node, CDK, Pulumi, etc.)
4. Add project-specific setup at the bottom of `setup.sh`
5. Reopen in container

## First run checklist

```
opencode        # launch, then /connect to configure a provider
gh auth login   # browser OAuth
aws configure   # or set AWS_PROFILE - ~/.aws is already mounted from host
```
