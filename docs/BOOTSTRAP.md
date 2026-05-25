# Bootstrap on a fresh machine

Order matters. Each step is checkable.

## 0. Prerequisites

```bash
# macOS via brew
brew install node jq git
# uv (router-maestro installer)
curl -LsSf https://astral.sh/uv/install.sh | sh
# Claude Code (https://claude.ai/code) — install per official instructions
```

## 1. Clone & install this repo

```bash
git clone https://github.com/tanlon2miracle-ops/claude-code-setup
cd claude-code-setup
./install.sh
```

Verifies prerequisites, copies `CLAUDE.md` + the 3 fragments to `~/.claude/` and
`~/.config/claude/`, and drops a placeholder `~/.openclaw/openclaw.json`.

## 2. Language-specific rules

```bash
git clone https://github.com/affaan-m/everything-claude-code /tmp/ecc
cd /tmp/ecc && ./install.sh typescript python golang   # pick your stacks
```

This populates `~/.claude/rules/{common,typescript,...}` — referenced automatically
by file type.

## 3. router-maestro (multi-provider proxy)

```bash
uv tool install router-maestro
# OAuth flow for GitHub Copilot:
router-maestro setup copilot
# Apply the Responses-API ID sanitize patch:
cd "$(uv tool dir)/router-maestro"/lib/python*/site-packages
patch -p1 < ~/path/to/claude-code-setup/router-maestro/patches/copilot-fc-sanitize.patch
# Start:
router-maestro serve --port 8787
```

Verify: `curl -s http://127.0.0.1:8787/health`.

## 4. openclaw gateway (optional but recommended)

```bash
npm i -g openclaw
openclaw onboard          # interactive wizard
```

Then edit `~/.openclaw/openclaw.json` and replace every `<PLACEHOLDER>` with the
value from your `.env`.

## 5. Tavily search (optional)

```bash
mkdir -p ~/.openclaw/secrets
echo "<your_tavily_key>" > ~/.openclaw/secrets/tavily_api_key
chmod 600 ~/.openclaw/secrets/tavily_api_key
```

## 6. Verify

See [VERIFICATION.md](./VERIFICATION.md).
