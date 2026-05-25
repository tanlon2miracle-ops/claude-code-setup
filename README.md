# claude-code-setup

Reproducible Claude Code global config — drop onto a fresh machine and get the same
multi-model / multi-phase workflow up in a few minutes.

## What's inside

```
claude/
  CLAUDE.md                     # ~40-line main entry, @-imports the fragments below
  config/
    workflow.md                 # 5-phase protocol (Codex/Gemini cross-validation)
    tools.md                    # local command cheat-sheet + search-skill routing
    conventions.md              # language-agnostic coding standards

router-maestro/patches/
  copilot-fc-sanitize.patch     # fixes `fc-XXXX` -> `fc_XXXX` for Responses API

openclaw/
  openclaw.example.json         # sanitized template (all secrets replaced)

docs/
  ARCHITECTURE.md               # data flow & component map
  BOOTSTRAP.md                  # step-by-step install on a fresh machine
  VERIFICATION.md               # how to confirm the setup works

install.sh                      # idempotent installer
.env.example                    # placeholders for every key you may need
```

## Quick start

```bash
git clone https://github.com/tanlon2miracle-ops/claude-code-setup
cd claude-code-setup
./install.sh
```

Then follow the printed "Next steps" (router-maestro install, language rules, Tavily key).

## Companion tools

- [Claude Code](https://claude.ai/code) — the CLI itself
- [router-maestro](https://pypi.org/project/router-maestro/) — multi-provider OAuth proxy
- [openclaw](https://www.npmjs.com/package/openclaw) — local agent gateway
- [affaan-m/everything-claude-code](https://github.com/affaan-m/everything-claude-code) — language-specific rules

## Security

Every config in this repo is sanitized — no API keys, no personal paths, no Discord
IDs. Fill in your own values via `.env` (gitignored) or the placeholders in
`openclaw.example.json`. See `docs/VERIFICATION.md` for the scan command.

## License

MIT
