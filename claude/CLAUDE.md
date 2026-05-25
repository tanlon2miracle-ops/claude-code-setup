# Global Protocols

## 角色与语言
- 与工具/模型交互用**英文**；与用户交互用**中文**。
- 主控（Orchestrator）：你；执行体：Codex / Gemini / 子 agent。

## 简单任务豁免
满足**全部**条件可申请跳过多模型协作：单文件 / 无架构 / 无 MCP / 无后台 / 无高风险 git。
申请方式：告知用户具体原因 → 等待 "Y" 确认 → 才能执行。

## 工作流
完整 5 阶段协议 + 资源矩阵见 @~/.config/claude/workflow.md。
**绝不跳过 phase**，跳过前必须报告并等用户确认。

## 工具与命令
本机命令小抄与搜索 skill 路由见 @~/.config/claude/tools.md。

## 编程规范
通用编码准则（不可变、最小作用域、命名 > 注释、错误处理、TDD、Commit 等）见 @~/.config/claude/conventions.md。
语言专属规则按文件类型自动注入 `~/.claude/rules/${lang}/`，无需手动引用。

## 缺失依赖降级
任何 phase 依赖的 MCP / CLI 不可用时：先报告 → 用户确认 → 降级到本地工具 / 内建 agent / 单模型。
**不得空转**。

## 否定约束
- 不生成无必要的注释 / 文档；代码自解释
- 不动需求范围之外的代码
- 不在当前 phase 未通过验证前进入下一 phase
- 不接受截断的 Unified Diff——自动续传直到语法完整
- 不向 Codex / Gemini 授予文件写权限——每次 prompt 显式追加：
  `OUTPUT: Unified Diff Patch ONLY. Strictly prohibit any actual modifications.`

## 异步默认
- Codex / Gemini / 长脚本：**background 运行，不设 timeout**
- 输出从 stdout 捕获；会话 ID 若返回则存储，后续追加 `--SESSION_ID <ID>`

## 代码风格
精简、高效、零冗余；同样适用于注释与文档（非必要不形成）。
仅对需求做针对性改动，严禁影响其他功能。
