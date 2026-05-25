# Workflow — 5 Phase 协议 + 资源矩阵

> 主 CLAUDE.md 通过 `@~/.config/claude/workflow.md` 引用本文件。

## 通则

- **止损**：当前 phase 输出未通过验证前，不进入下一 phase。
- **报告**：实时向用户播报"当前 phase / 下一 phase"。
- **跳过 phase = 危险操作**：必须先报告原因并等用户明确 "Y"。
- **缺失依赖降级**：依赖的 MCP/CLI 不可用时先报告 → 经用户确认 → 降级到本地工具 / 内建 agent / 单模型，**不得空转**。
- **Gemini 当前状态**：未接入，单 Codex 模式跑 Phase 2/3/5 是合规降级。
- **Codex 安全**：每次 prompt 显式追加 `OUTPUT: Unified Diff Patch ONLY. Strictly prohibit any actual modifications.`，read-only 沙箱。
- **Codex/长脚本**：用 background，不设 timeout。

## Phase 1 — 上下文检索

| 项 | 内容 |
|---|---|
| 触发 | 任何代码/建议产出前 |
| 优先工具 | `Explore` agent → `Grep` / `Glob` / `Read` |
| 可选增强 | `mcp__auggie-mcp__codebase-retrieval`（若装了） |
| 输出 | 相关类/函数/变量**完整签名与定义** |
| 禁令 | 禁基于假设回答；上下文不足必须递归补 |
| 收尾 | 需求模糊时输出引导性问题清单，对齐边界 |

## Phase 2 — 多模型协作分析

| 项 | 内容 |
|---|---|
| 触发 | Phase 1 完成 |
| 分发 | 原始需求 + **入口文件与行号**（不贴 snippet）→ Codex（+ Gemini 若可用） |
| 输出 | Step-by-step 实施计划（含适度伪代码） |
| **Hard Stop** | 向用户展示最终方案，加粗追问 **"Shall I proceed with this plan? (Y/N)"**，停笔等回复 |
| 禁令 | 未收到 "Y" 前禁止进入 Phase 3 或调任何编辑/读取工具 |

## Phase 3 — 原型获取

| 路线 | 模型 | 上下文限 | 用途 |
|---|---|---|---|
| **A 前端 / UI / 样式** | Gemini | < 32k | CSS / React / Vue 视觉与样式基准 |
| **B 后端 / 逻辑 / 算法** | Codex | 大 | 复杂逻辑、算法、Debug |

- 通用约束：**仅 Unified Diff Patch**，禁真实修改。
- Gemini 不可用时 → Route A 也由 Codex 出，但前端视觉细节由你（主控）审视补齐。
- Gemini 后端建议**客观审视**（其后端能力弱）。

## Phase 4 — 编码实施

- 基于 Phase 3 原型**重写**为企业级代码，去冗余。
- **非必要不写注释/文档**；代码自解释。
- **最小作用域**：变更只覆盖需求范围；强制审查副作用。
- 把其他模型的 patch 当"脏原型"：读 diff → 思维沙箱模拟 → 重构 → 落码。

## Phase 5 — 审计与交付

- 变更落地后**立即并行**调用 Codex（+ Gemini）做 Code Review。
- 整合反馈做针对性修复，再交付。
- 同步触发本机内建 reviewer：`${语言}-reviewer` + `security-reviewer`（并行）。

## 资源矩阵速查

| Phase | 主力 | 输入 | 输出 | 关键约束 |
|---|---|---|---|---|
| 1 检索 | Explore / Grep / (Auggie) | NL（英文） | 完整签名 | 禁假设、必要时递归 |
| 2 规划 | Codex (+Gemini) | 原始需求 | Step plan | 双模型交叉验证，Hard Stop 等 "Y" |
| 3A UI | Gemini | <32k 英文 | Diff | 唯一前端视觉权威 |
| 3B Logic | Codex | 英文 | Diff | 零写入权 |
| 4 落码 | Claude（自） | 内部 | 生产代码 | 精简、最小作用域 |
| 5 审计 | Codex (+Gemini) + 内建 reviewer | Diff + 文件 | 评审意见 | 强制并行 |
