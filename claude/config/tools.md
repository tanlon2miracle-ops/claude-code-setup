# Tools — 本机命令小抄与 Skill 路由

> 主 CLAUDE.md 通过 `@~/.config/claude/tools.md` 引用本文件。
> 这里只列**本机已配置且经过验证**的工具；通用命令不复述。

## Router-Maestro（多模型 OAuth 代理，127.0.0.1:8787）

```bash
rm-start      # 用 6478 代理启动 server（拉 Copilot 全量模型必需）
rm-stop
rm-log        # 实时日志
rm-which      # 查当前优先级

# 热切换
rm-gpt54 / rm-gpt55 / rm-opus47 / rm-opus47-1m / rm-opus46
```

详细文档：见 router-maestro 项目 README。

## OpenClaw（本地 agent gateway，18789）

```bash
sh ~/.openclaw/restart-gateway.sh
openclaw agent -m "<msg>" --agent main --local
openclaw config set --strict-json <key> <json>
openclaw status / openclaw gateway
```

默认模型：`rm-responses/github-copilot/gpt-5.5`（已打 fc- → fc_ sanitize 补丁）

## Codex CLI（read-only 沙箱，零写入）

```bash
codex exec -C "<project_dir>" --sandbox read-only --full-auto --skip-git-repo-check \
  "<PROMPT>... OUTPUT: Unified Diff Patch ONLY. Strictly prohibit any actual modifications."
```

- 总是 background 运行，不设 timeout
- stdout 直接捕获即 patch

## 搜索能力（多 skill 复用，按场景路由）

| 场景 | Skill / 命令 | 备注 |
|---|---|---|
| 日常事实 / 新闻 / 对比 | `tavily-search`（默认） | key 已落 `~/.openclaw/secrets/tavily_api_key` |
| 写代码前查现成方案 | `search-first` | 对应 Phase 0 "Research & Reuse" |
| 多源带引用的深研 | `deep-research` | firecrawl + exa MCP |
| 代码 / 库 / 公司语义搜 | `exa-search` | 需 exa MCP |
| 不确定走哪条 | `search-router` | 自动按成本/确定性路由 |
| 省 Tavily 配额 | `free-search` | DDG + Wikipedia + SearxNG 兜底 |
| 行业 / 营销 / 客户研究 | `content-research-writer` / `market-research` | 模板化输出 |

### Tavily 直调命令（脚本可复用）

```bash
node ~/.openclaw/skills/tavily-search/scripts/search.mjs "<query>" -n 5
node ~/.openclaw/skills/tavily-search/scripts/search.mjs "<query>" --deep --topic news
node ~/.openclaw/skills/tavily-search/scripts/extract.mjs "<url>"
```

## 内建 Agent 路由（≈ 47 个）

按场景速选（详见全局 `~/.claude/rules/common/agents.md`）：

- 规划 / 架构 → `planner` / `architect` / `Plan`
- 探索 / 检索 → `Explore`（默认） / `general-purpose` / `docs-lookup`
- TDD → `tdd-guide`
- E2E → `e2e-runner`
- 代码审查 → `${语言}-reviewer` + `security-reviewer`（**并行**）
- Build 红 → `${语言}-build-resolver`
- 性能 → `performance-optimizer`
- 死代码 → `refactor-cleaner`
- 文档 → `doc-updater`
- 多通道消息 → `chief-of-staff`
- 开源化 → `opensource-forker` → `sanitizer` → `packager`

## SSD（规范与记录）链路

```
/prp-prd <idea>            # 交互式 PRD 生成
  → docs/prds/<name>.prd.md
/prp-plan <prd-path>       # PRD → 实施计划（TDD bite-sized）
  → docs/plans/YYYY-MM-DD-<feature>.md
执行 → /code-review
```

跨 session 大工程：用 `blueprint` skill（一句话 → 多 PR 构造蓝图）。
反向从老代码抽 spec：`spec-miner` skill。
