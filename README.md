# AI Agent Sandbox — DevContainer

A ready-to-use [DevContainer](https://containers.dev) that gives AI coding agents (Claude Code, OpenCode, GitHub Copilot, …) a fully isolated, secure environment to **execute code, browse the web, manage files, and run containers** — without touching your host machine.

---

## How It Works

The container lifecycle runs in two phases:

| Phase           | Hook                | Script               | What it does                                                                                       |
| :-------------- | :------------------ | :------------------- | :------------------------------------------------------------------------------------------------- |
| **Build**       | `postCreateCommand` | `setup.sh`           | Reads flags from `devcontainer.env` and installs selected tools (Claude Code, Playwright, extras…) |
| **Every start** | `postStartCommand`  | `install-skills.mjs` | Reads `skills.txt` and installs each agent skill via `npx skills add`, one at a time               |

---

## 🚀 Quick Start

```bash
# 1. Clone the repository
git clone <repo-url> && cd devcontainer-ai

# 2. Copy the environment template
cp .devcontainer/devcontainer.env.example .devcontainer/devcontainer.env
# Edit the file to toggle tools and add API keys

# 3. Open in VS Code and launch the DevContainer
code .
# → Command Palette → "Dev Containers: Reopen in Container"
```

> After the container builds, skills are automatically installed on every start — no extra steps needed.

### Rebuild after changing `devcontainer.env`

```
VS Code → Command Palette → Dev Containers: Rebuild Container
```

---

## ⚙️ Configuration

### `devcontainer.env` — tool flags & secrets

Copy `devcontainer.env.example` to `devcontainer.env` (git-ignored) and adjust:

```dotenv
# Toggle tools (true = install, anything else = skip)
INSTALL_CLAUDE_CODE=true
INSTALL_PLAYWRIGHT=true
INSTALL_OPENCODE=true
INSTALL_EXTRAS=true

# API keys (optional)
ANTHROPIC_API_KEY=sk-ant-...
OPENAI_API_KEY=sk-...
GITHUB_TOKEN=ghp_...
```

Changes require a **container rebuild**.

### `skills.txt` — agent skills

One `npx skills add` command per line. Installed on every container start — no rebuild needed.

```
# .devcontainer/skills.txt
npx skills add https://github.com/vercel-labs/skills --skill find-skills
npx skills add https://github.com/microsoft/playwright-cli --skill playwright-cli
npx skills add https://github.com/anthropics/skills --skill skill-creator
```

Blank lines and lines starting with `#` are ignored. Skills are installed to `.agents/skills/` (universal) and also to `.claude/skills/` if Claude Code is detected.

Browse available skills at [skills.sh](https://skills.sh).

---

## 📦 What's Inside

### Always installed (DevContainer Features)

| Component             | Version                                             | Purpose                                                                     |
| :-------------------- | :-------------------------------------------------- | :-------------------------------------------------------------------------- |
| **Base image**        | `mcr.microsoft.com/devcontainers/base:ubuntu-24.04` | Ubuntu 24.04 + Zsh + Oh My Zsh + `vscode` user                              |
| **Node.js** (via nvm) | LTS                                                 | Runtime for Playwright, Claude Code, npm ecosystem                          |
| **Python**            | 3.12                                                | ML/AI frameworks, scripting                                                 |
| **Docker-in-Docker**  | latest + Compose v2                                 | Full Docker daemon inside the container — agents can build & run containers |
| **Git LFS**           | latest                                              | Large file support for repos with binaries / models                         |
| **GitHub CLI**        | latest                                              | Repos, PRs, issues, Actions (`gh`)                                          |
| **Copilot CLI**       | latest                                              | GitHub Copilot CLI (`copilot`)                                              |

### Conditionally installed (via `devcontainer.env`)

| Variable              | Default | Tool                                                                                       |
| :-------------------- | :------ | :----------------------------------------------------------------------------------------- |
| `INSTALL_CLAUDE_CODE` | `true`  | **Claude Code** — Anthropic's autonomous coding agent CLI                                  |
| `INSTALL_PLAYWRIGHT`  | `true`  | **Playwright + Chromium** — headless browser for web automation & scraping                 |
| `INSTALL_OPENCODE`    | `true ` | **OpenCode** — OpenCode coding agent CLI                                                   |
| `INSTALL_EXTRAS`      | `true`  | **Dev utilities** — ripgrep, fd, bat, jq, yq, tree, htop, tmux, fzf, build-essential, xvfb |

### VS Code Extensions (auto-installed)

`github.copilot`, `github.copilot-chat`, `ms-python.python`, `ms-python.vscode-pylance`, `dbaeumer.vscode-eslint`, `esbenp.prettier-vscode`, `ms-azuretools.vscode-docker`, `EditorConfig.EditorConfig`, `streetsidesoftware.code-spell-checker`

---

## 📁 File Structure

```
.devcontainer/
├── devcontainer.json          # Container definition (features, hooks, extensions)
├── devcontainer.env           # Your local flags & secrets — git-ignored
├── devcontainer.env.example   # Committed template
├── skills.txt                 # One npx skills add command per line
└── scripts/
    ├── setup.sh               # postCreateCommand — installs tools
    └── install-skills.mjs     # postStartCommand — installs agent skills
```

---

## Verify the DevContainer setup

A script is available that you can launch with `./.devcontainer/tests/verify.sh` to validate that your DevContainer is working properly. It can be normal that some failed occured, it depends on what you want to install, if you are logged...

<img src=".github/assets/verify.png">

---

## 🔒 Security Notes

- `devcontainer.env` is listed in `.gitignore` — API keys never leak to git.
- The container runs as the non-root `vscode` user.
- `--privileged` is required for Docker-in-Docker; the DevContainer itself is the security boundary.
- Agent skills run with full agent permissions — review them before use.

---
