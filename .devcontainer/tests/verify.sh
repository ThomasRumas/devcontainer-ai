#!/bin/bash
# =============================================================================
# DevContainer — Smoke Test Suite
# =============================================================================
# Runs functional checks for all optional tools. Every test runs regardless
# of others — review KOs knowing some may be expected (tool not installed).
#
# Usage:  bash .devcontainer/verify.sh
# =============================================================================

# No set -e — we want all tests to run even after failures

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
BOLD="\033[1m"
GREEN="\033[1;32m"
RED="\033[1;31m"
YELLOW="\033[1;33m"
CYAN="\033[1;36m"
DIM="\033[2m"
RESET="\033[0m"

PASS=0
FAIL=0
results=()

ok()   { echo -e "  ${GREEN}✓ PASS${RESET}  $*"; ((PASS++)); results+=("PASS  $*"); }
fail() { echo -e "  ${RED}✗ FAIL${RESET}  $*"; ((FAIL++)); results+=("FAIL  $*"); }

section() {
  echo ""
  echo -e "${BOLD}${CYAN}▶ $*${RESET}"
  echo -e "${DIM}$(printf '─%.0s' {1..50})${RESET}"
}

run_test() {
  local label="$1"; shift
  local output exit_code
  output=$(eval "$@" 2>&1)
  exit_code=$?
  if [ $exit_code -eq 0 ]; then
    ok "$label"
  else
    fail "$label"
    # Show first line of error for quick diagnosis
    local first_line
    first_line="$(echo "$output" | head -1)"
    [ -n "$first_line" ] && echo -e "         ${DIM}↳ ${first_line}${RESET}"
  fi
}

# ---------------------------------------------------------------------------
# Header
# ---------------------------------------------------------------------------
echo ""
echo -e "${BOLD}=========================================${RESET}"
echo -e "${BOLD} DevContainer Smoke Tests${RESET}"
echo -e "${BOLD}=========================================${RESET}"
echo -e "${DIM} $(date)${RESET}"

# ---------------------------------------------------------------------------
# 1. Base runtimes (always expected)
# ---------------------------------------------------------------------------
section "Base Runtimes"
run_test "Node.js available"   "node --version"
run_test "npm available"       "npm --version"
run_test "Python 3 available"  "python3 --version"
run_test "pip available"       "pip --version"
run_test "Docker available"    "docker info --format '{{.ServerVersion}}'"
run_test "Git available"       "git --version"
run_test "curl available"      "curl --version"
run_test "wget available"      "wget --version"

# ---------------------------------------------------------------------------
# 2. Claude Code
# ---------------------------------------------------------------------------
section "Claude Code"
run_test "claude binary in PATH"   "command -v claude"
run_test "claude --version works"  "claude --version"

# ---------------------------------------------------------------------------
# 3. OpenCode
# ---------------------------------------------------------------------------
section "OpenCode"
run_test "opencode binary in PATH"   "command -v opencode"
run_test "opencode --version works"  "opencode --version"

# ---------------------------------------------------------------------------
# 4. GitHub CLI
# ---------------------------------------------------------------------------
section "GitHub CLI"
run_test "gh binary in PATH"    "command -v gh"
run_test "gh --version works"   "gh --version"
run_test "gh auth status"       "gh auth status"

# ---------------------------------------------------------------------------
# 5. GitHub Copilot CLI
# ---------------------------------------------------------------------------
section "GitHub Copilot CLI"
run_test "gh copilot extension installed"  "gh extension list | grep -q copilot"
run_test "gh copilot --version works"      "gh copilot --version"

# ---------------------------------------------------------------------------
# 6. Extra utilities
# ---------------------------------------------------------------------------
section "Extra Utilities"
run_test "ripgrep (rg)"  "rg --version"
run_test "fd"            "fd --version"
run_test "bat"           "bat --version"
run_test "jq"            "jq --version"
run_test "yq"            "yq --version"
run_test "tree"          "tree --version"
run_test "fzf"           "fzf --version"
run_test "tmux"          "tmux -V"
run_test "htop"          "htop --version"
run_test "xvfb"          "command -v Xvfb"
run_test "unzip"         "unzip -v"
run_test "zip"           "zip --version"

# Quick functional smoke for jq and yq
run_test "jq parses JSON"  'echo "{\"ok\":true}" | jq -e .ok'
run_test "yq parses YAML"  'echo "ok: true" | yq -e .ok'

# ---------------------------------------------------------------------------
# 7. skills CLI
# ---------------------------------------------------------------------------
section "skills CLI"
run_test "skills binary in PATH"  "command -v skills"
run_test "skills --version works" "skills --version"
run_test "skills list runs"       "skills list"

# ---------------------------------------------------------------------------
# 8. Playwright CLI (functional: fetch a real webpage)
# ---------------------------------------------------------------------------
section "Playwright CLI"
run_test "playwright-cli binary in PATH"  "command -v playwright-cli"

# Open browser, navigate, take snapshot, close — verifies the full chain
playwright-cli open https://example.com >/dev/null 2>&1
SNAP=$(playwright-cli snapshot 2>&1)
playwright-cli close >/dev/null 2>&1

if echo "$SNAP" | grep -qi "example"; then
  ok "playwright-cli fetches https://example.com (content found)"
else
  fail "playwright-cli fetches https://example.com (unexpected output)"
  echo -e "         ${DIM}↳ $(echo "$SNAP" | head -3)${RESET}"
fi

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
TOTAL=$((PASS + FAIL))
echo ""
echo -e "${BOLD}=========================================${RESET}"
if [ "$FAIL" -eq 0 ]; then
  echo -e "${BOLD}${GREEN} All ${TOTAL} tests passed ✓${RESET}"
else
  echo -e "${BOLD} Results: ${GREEN}${PASS} passed${RESET} / ${RED}${FAIL} failed${RESET} / ${TOTAL} total"
fi
echo -e "${BOLD}=========================================${RESET}"

if [ "$FAIL" -gt 0 ]; then
  echo ""
  echo -e "${YELLOW}Failed tests:${RESET}"
  for r in "${results[@]}"; do
    [[ "$r" == FAIL* ]] && echo -e "  ${RED}✗${RESET} ${r#FAIL  }"
  done
fi
echo ""

exit "$FAIL"
