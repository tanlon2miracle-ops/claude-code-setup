# Architecture

```
                    ┌─────────────────┐
                    │  Claude Code    │  (CLI / IDE)
                    └────────┬────────┘
                             │ Anthropic Messages API
                             ▼
                    ┌─────────────────┐
                    │ router-maestro  │  127.0.0.1:8787
                    │  - Anthropic    │  multi-protocol gateway
                    │  - OpenAI Chat  │  OAuth (Copilot) backed
                    │  - OpenAI Resp. │  + fc-/fc_ sanitize patch
                    └────────┬────────┘
                             │
                ┌────────────┼─────────────┐
                ▼            ▼             ▼
        GitHub Copilot   OpenRouter     Groq / Kimi
        (Claude / GPT /  (fallback)     (fallback)
         Gemini models)


  Claude Code subagents can also reach a local agent gateway:

                    ┌─────────────────┐
                    │   openclaw      │  18789
                    │   gateway       │  agent orchestration,
                    │                 │  Discord channel,
                    │                 │  search skills (Tavily/Exa)
                    └─────────────────┘

  Config hierarchy:
    ~/.claude/CLAUDE.md
      ├── @~/.config/claude/workflow.md      (5-phase protocol)
      ├── @~/.config/claude/tools.md         (command cheat-sheet)
      ├── @~/.config/claude/conventions.md   (coding standards)
      └── ~/.claude/rules/{common,${lang}}/  (auto-injected by file type)
```

## Key design choices

- **Main CLAUDE.md ≤ 50 lines.** Everything else is a `@path` import so the global
  prompt stays cheap (~600 tokens vs 2300 before).
- **No hooks.** Easier to debug than PostToolUse/Stop magic. Skills handle the heavy
  lifting.
- **Codex/Gemini have zero write permission.** Every prompt to them ends with
  `OUTPUT: Unified Diff Patch ONLY. Strictly prohibit any actual modifications.`
- **Tavily key lives in `~/.openclaw/secrets/tavily_api_key`** (chmod 600), not in
  the JSON config — easier to rotate.
