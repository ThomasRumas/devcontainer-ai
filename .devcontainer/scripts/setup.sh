#!/bin/bash
# =============================================================================
# DevContainer — Conditional Setup Script
# =============================================================================
# This script is executed by postCreateCommand. It reads boolean environment
# variables (set via .devcontainer/devcontainer.env) and installs tools
# accordingly.  Set a variable to "true" to enable, anything else to skip.
#
# Usage:  bash .devcontainer/setup.sh
# =============================================================================
set -euo pipefail

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
BOLD="\033[1m"
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
CYAN="\033[1;36m"
RESET="\033[0m"

log()  { echo -e "${GREEN}[setup]${RESET} ${BOLD}$*${RESET}"; }
info() { echo -e "${CYAN}[setup]${RESET} $*"; }
skip() { echo -e "${YELLOW}[setup]${RESET} ⏭  Skipping $* (disabled)"; }

SECONDS=0  # built-in timer

# ---------------------------------------------------------------------------
# 1. Claude Code (Anthropic)
# ---------------------------------------------------------------------------
if [ "${INSTALL_CLAUDE_CODE:-false}" = "true" ]; then
  log "Installing Claude Code..."
  npm install -g @anthropic-ai/claude-code
  info "Claude Code $(claude --version 2>/dev/null || echo '(version check skipped)') installed ✓"
else
  skip "Claude Code"
fi

# ---------------------------------------------------------------------------
# 2. Playwright + Chromium (ARM64-compatible bundled browser)
# ---------------------------------------------------------------------------
if [ "${INSTALL_PLAYWRIGHT:-false}" = "true" ]; then
  log "Installing Playwright + Chromium (with system deps)..."
  npx --yes playwright install-deps
  npm install -g @playwright/cli@latest
  # Use install-browser instead of install to avoid channel:chromium in the
  # generated config — bundled Playwright Chromium works on ARM64.
  playwright-cli install
  info "Playwright CLI $(playwright-cli --version 2>/dev/null || echo '?') + Chromium installed ✓"
else
  skip "Playwright"
fi

# ---------------------------------------------------------------------------
# 3. OpenCode
# ---------------------------------------------------------------------------
if [ "${INSTALL_OPENCODE:-false}" = "true" ]; then
  log "Installing OpenCode..."
  npm install -g opencode-ai
  info "OpenCode installed ✓"
else
  skip "OpenCode"
fi

# ---------------------------------------------------------------------------
# 4. Extra developer utilities
# ---------------------------------------------------------------------------
if [ "${INSTALL_EXTRAS:-false}" = "true" ]; then
  log "Installing extra developer utilities..."
  sudo apt-get update -qq
  sudo apt-get install -y -qq \
    build-essential \
    ripgrep \
    fd-find \
    bat \
    jq \
    tree \
    htop \
    tmux \
    fzf \
    curl \
    wget \
    unzip \
    zip \
    xvfb

  # Ubuntu ships bat as "batcat" — create a convenience symlink
  if command -v batcat &>/dev/null && ! command -v bat &>/dev/null; then
    sudo ln -sf "$(command -v batcat)" /usr/local/bin/bat
    info "Symlinked batcat → bat"
  fi

  # Ubuntu ships fd as "fdfind" — create a convenience symlink
  if command -v fdfind &>/dev/null && ! command -v fd &>/dev/null; then
    sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd
    info "Symlinked fdfind → fd"
  fi

  # Install yq (YAML processor) — latest release binary
  YQ_VERSION=$(curl -sL https://api.github.com/repos/mikefarah/yq/releases/latest | jq -r '.tag_name')
  YQ_ARCH=$(dpkg --print-architecture)
  if [ "$YQ_ARCH" = "amd64" ]; then YQ_ARCH="amd64"; elif [ "$YQ_ARCH" = "arm64" ]; then YQ_ARCH="arm64"; fi
  curl -sL "https://github.com/mikefarah/yq/releases/download/${YQ_VERSION}/yq_linux_${YQ_ARCH}" -o /tmp/yq
  chmod +x /tmp/yq
  sudo mv /tmp/yq /usr/local/bin/yq
  info "yq ${YQ_VERSION} installed ✓"

  info "Extra utilities installed ✓"
else
  skip "Extra utilities"
fi

# ---------------------------------------------------------------------------
# 5. skills CLI (global — always installed)
# ---------------------------------------------------------------------------
log "Installing skills CLI globally..."
npm install -g skills
info "skills CLI $(npx skills --version 2>/dev/null || echo '(installed)') ✓"

# ---------------------------------------------------------------------------
# Cleanup
# ---------------------------------------------------------------------------
log "Cleaning up APT cache..."
sudo apt-get autoremove -y -qq 2>/dev/null || true
sudo apt-get clean 2>/dev/null || true
sudo rm -rf /var/lib/apt/lists/* 2>/dev/null || true

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
echo ""
log "========================================="
log " Setup complete in ${SECONDS}s"
log "========================================="
echo ""
info "Installed runtimes (always available):"
info "  • Node.js  : $(node --version 2>/dev/null || echo 'N/A')"
info "  • Python   : $(python3 --version 2>/dev/null || echo 'N/A')"
info "  • Docker   : $(docker --version 2>/dev/null || echo 'N/A')"
info "  • Git      : $(git --version 2>/dev/null || echo 'N/A')"
echo ""
info "Conditional tools:"
info "  • GitHub CLI   : $(gh --version 2>/dev/null | head -1 || echo 'not installed')"
info "  • Claude Code  : $(claude --version 2>/dev/null || echo 'not installed')"
info "  • Playwright   : $(playwright-cli --version 2>/dev/null || echo 'not installed')"
info "  • OpenCode     : $(opencode --version 2>/dev/null || echo 'not installed')"
info "  • skills CLI   : $(skills --version 2>/dev/null || echo 'not installed')"
echo ""
