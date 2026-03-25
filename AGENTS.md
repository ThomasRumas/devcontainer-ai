# 🤖 Agent Sandbox: Autonomous Execution Environment

## 🎯 Project Vision
The primary objective is to develop a highly specialized **DevContainer** that functions as a secure, sandboxed environment for AI agents. This setup provides the agent with the necessary autonomy to execute code, browse the web, and manage files without compromising the host machine's security or configuration.

## 🛠️ Sandbox Architecture
To transition from "reasoning" to "acting," the agent requires a comprehensive suite of tools pre-configured within the container.

### 1. Headless Web Interaction
To enable the agent to perform real-time research or interact with web-based interfaces:
* **Browser Runtimes:** Pre-installed Chromium via **Playwright** (conditionally installed via `INSTALL_PLAYWRIGHT`).
* **Virtual Display:** **XVFB** available when extras are enabled — Playwright runs headless by default, XVFB is only needed for headed mode.
* **Network Stack:** `curl`, `wget`, and full network access for data retrieval.

### 2. Isolated Code Execution
The agent must be able to run, debug, and iterate on the code it generates:
* **Multi-Language Runtimes:** Python 3.12 (pip/venv), Node.js LTS (npm).
* **Docker-in-Docker:** Full Docker daemon + Compose v2 — agents can build images, run containers, and manage stacks without touching the host.
* **Developer Tooling:** `git` + LFS, `jq`/`yq` for data processing, `build-essential` for compiling native modules.
* **Shell Access:** Full Zsh environment (Oh My Zsh) for process and file management.

### 3. Safety & Persistence
* **Non-Root Execution:** Running as the `vscode` user with sudo access only when needed.
* **Workspace Persistence:** Mounted volumes ensure agent progress is saved across sessions.
* **Isolated Docker:** Docker-in-Docker means the agent's containers are fully isolated from the host's Docker daemon.
* **Environment file excluded from git:** `.devcontainer/devcontainer.env` is in `.gitignore` — API keys never leak.

---

## 📋 File Structure

```
.devcontainer/
├── devcontainer.json          # Main DevContainer configuration
├── devcontainer.env           # Your local flags & secrets (git-ignored)
├── devcontainer.env.example   # Template — committed to git
└── setup.sh                   # Conditional installation script
```

---

## 🔧 Adding API Keys

Edit `.devcontainer/devcontainer.env` and add your keys:

```bash
ANTHROPIC_API_KEY=sk-ant-...
OPENAI_API_KEY=sk-...
GITHUB_TOKEN=ghp_...
```

These will be available as environment variables inside the container.

---

## 🚀 Autonomy Goals
1.  **Self-Correction:** The agent should run unit tests, capture error logs, and iterate on its own code until it passes.
2.  **Autonomous Research:** Capability to navigate complex technical documentation (e.g., MDN, AWS Docs) to find implementation details.
3.  **Task Delegation:** Ability to spawn sub-processes or secondary scripts within the sandbox to handle parallel tasks.
4.  **Container Management:** Agents can use Docker to build, run, and orchestrate containers for testing and deployment.

---

> **Security Note:** The `devcontainer.env` file may contain API keys and is excluded from git via `.gitignore`. Never commit secrets. The `--privileged` flag is required for Docker-in-Docker but is acceptable because the DevContainer itself is the security boundary.

## References
* [DevContainer Specification](https://containers.dev)
* [DevContainer Features](https://containers.dev/features)
* [Playwright](https://playwright.dev)
* [Claude Code](https://docs.anthropic.com/en/docs/claude-code)
* [GitHub CLI](https://cli.github.com)