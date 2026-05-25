# Verification

Run these after `install.sh` and the manual steps from `BOOTSTRAP.md`.

## 1. Config files in place

```bash
wc -l ~/.claude/CLAUDE.md                  # expect <= 50
ls ~/.config/claude/                       # expect workflow.md tools.md conventions.md
```

## 2. Claude Code sees the imports

Open a new Claude Code session and ask:

> 简述你的 5 阶段 workflow。

It should recite Phase 1-5 (Context Retrieval → Multi-model Plan → Prototype →
Implement → Audit). If it can't, the `@~/.config/claude/workflow.md` import isn't
resolving — check that the path is absolute or use the `@~/...` shorthand.

## 3. router-maestro reachable

```bash
curl -s http://127.0.0.1:8787/health
curl -s http://127.0.0.1:8787/api/anthropic/v1/messages \
  -H "x-api-key: $ROUTER_MAESTRO_KEY" -H "anthropic-version: 2023-06-01" \
  -d '{"model":"github-copilot/claude-haiku-4.5","max_tokens":32,"messages":[{"role":"user","content":"hi"}]}'
```

## 4. openclaw agent works

```bash
openclaw status
openclaw agent -m "say hi" --agent main --local
```

## 5. Tavily search works (if key installed)

```bash
node ~/.openclaw/skills/tavily-search/scripts/search.mjs "what year is it" -n 3
```

## 6. Security re-scan (before sharing anything)

In the *cloned* repo dir:

```bash
grep -rEn 'tvly-|sk-or-v1-|ydc-sk-|gsk_|sk-rm-|AIzaSy|gho_|ghp_|MT[A-Za-z0-9]{40}|/Users/[a-zA-Z]+' . \
  | grep -v '.git/'
# Expected: 0 hits
```
