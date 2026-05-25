#!/usr/bin/env bash
# Idempotent installer for Claude Code global config.
# Re-running is safe; existing files are backed up before overwrite.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
CFG_DIR="$HOME/.config/claude"
TS="$(date +%s)"

bold() { printf "\033[1m%s\033[0m\n" "$*"; }

bold "[1/6] Checking prerequisites"
for cmd in node jq git; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "  ! missing: $cmd"; MISSING=1
  fi
done
if [ "${MISSING:-0}" = "1" ]; then
  echo "Install missing tools and re-run."; exit 1
fi
echo "  ok: node / jq / git"

bold "[2/6] Creating target directories"
mkdir -p "$CLAUDE_DIR" "$CFG_DIR" "$HOME/.openclaw/secrets"

bold "[3/6] Installing CLAUDE.md (with backup if present)"
if [ -f "$CLAUDE_DIR/CLAUDE.md" ]; then
  cp "$CLAUDE_DIR/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md.bak.$TS"
  echo "  backup: $CLAUDE_DIR/CLAUDE.md.bak.$TS"
fi
cp "$REPO_DIR/claude/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"

bold "[4/6] Installing fragment configs to ~/.config/claude/"
for f in workflow.md tools.md conventions.md; do
  if [ -f "$CFG_DIR/$f" ]; then
    cp "$CFG_DIR/$f" "$CFG_DIR/$f.bak.$TS"
  fi
  cp "$REPO_DIR/claude/config/$f" "$CFG_DIR/$f"
done
echo "  done: workflow.md / tools.md / conventions.md"

bold "[5/6] openclaw template (optional)"
if [ ! -f "$HOME/.openclaw/openclaw.json" ]; then
  cp "$REPO_DIR/openclaw/openclaw.example.json" "$HOME/.openclaw/openclaw.json"
  echo "  installed template -> ~/.openclaw/openclaw.json"
  echo "  ! Fill in placeholders (<TAVILY_API_KEY>, <ROUTER_MAESTRO_KEY>, etc.)"
else
  echo "  skipped: ~/.openclaw/openclaw.json already exists"
fi

bold "[6/6] Next steps (manual)"
cat <<'EOF'

  1) Install language rules (recommended):
       git clone https://github.com/affaan-m/everything-claude-code /tmp/ecc
       cd /tmp/ecc && ./install.sh typescript python golang

  2) Install router-maestro and apply the Copilot Responses-API patch:
       uv tool install router-maestro
       cd "$(uv tool dir)/router-maestro/lib/python*/site-packages"
       patch -p1 < REPO_DIR/router-maestro/patches/copilot-fc-sanitize.patch

  3) Tavily search key (if using tavily-search skill):
       mkdir -p ~/.openclaw/secrets
       echo "<your_tavily_key>" > ~/.openclaw/secrets/tavily_api_key
       chmod 600 ~/.openclaw/secrets/tavily_api_key

  4) Verify:
       wc -l ~/.claude/CLAUDE.md          # expect <= 50
       ls ~/.config/claude/               # expect workflow.md tools.md conventions.md
       claude --version                   # confirm CLI installed

See docs/BOOTSTRAP.md for full walkthrough.
EOF
