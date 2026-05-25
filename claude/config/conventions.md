# Coding Conventions — 通用编程规范

> 主 CLAUDE.md 通过 `@~/.config/claude/conventions.md` 引用本文件。
> 语言专属规则按文件类型自动注入：见 `~/.claude/rules/{typescript,python,golang,rust,...}/`。

## 核心准则（按重要度排序）

### 1. 不可变（首要）
- 永远返回新对象，不就地改 input
- 函数 = 输入 → 新输出，无隐式副作用
- 语言例外：Go 用指针接收器、Rust 用 `&mut` 是惯用法，按各语言 rules 文件覆盖

### 2. 最小作用域
- 修改严格限定在需求范围内，**禁止顺手优化**
- 看到坏代码记下来，单独提议；不夹带改动
- Bug fix ≠ 周边重构；一次性活儿 ≠ 抽象基础设施

### 3. 文件 / 函数尺寸
- 函数 < 50 行；文件 200-400 行常规，**硬上限 800**
- 嵌套 ≤ 4 层；超了就 early return / 抽函数
- 按 feature / domain 分目录，不按文件类型分

### 4. 命名 > 注释
- 命名能表达意图就不写注释
- 注释只写**为什么**（非显然约束、隐式不变量、规避 bug、惊讶行为）
- 禁写：解释代码做什么、引用当前任务/PR、"used by X" 这种会腐烂的话
- 禁多段 docstring；最多一行
- TS 文件禁 console.log；Python 禁 print 调试残留

### 5. 错误处理
- 边界（用户输入、外部 API、文件 / 网络）**强制验证**；内部代码信任类型
- 错误**显式处理**到每一层；禁静默吞掉
- UI 面向用户：友好提示；服务端：记录完整 context
- async 用 try/catch，`unknown` 用 type guard 收窄（TS）

### 6. 输入验证
- 系统边界用 schema（Zod / Pydantic / validator）
- 不信任外部数据：API 响应、用户输入、文件内容
- Fail fast + 清晰错误信息

### 7. 反过度工程
- 不为"未来可能"加抽象；3 处相似代码 < 一个仓促抽象
- 不加无法触发的错误处理 / fallback / 校验
- 不留半成品；不留 backwards-compatibility shim（除非用户明确要）
- 不删了功能还留 `// removed: xxx` 注释 / 不用的 `_var` 重命名

### 8. 安全（提交前自检）
- 无硬编码 secret（key / token / password）
- SQL：参数化查询，禁字符串拼接
- HTML / 模板：转义用户输入
- 文件路径：禁 `../` 穿越
- 凡涉及 auth / 支付 / 加密 / 用户数据 → 强制调 `security-reviewer` agent

### 9. 测试
- TDD 红 → 绿 → 重构
- 单元 + 集成 + E2E 全要；目标覆盖率 80%
- 测行为不测实现；公共 API 入手，不测私有
- 工厂函数造测试数据，不 `beforeEach` + 共享 mutable state
- 测试失败先怀疑实现，不动测试（除非测试本身错）

### 10. Commit
- 格式：`<type>: <description>`（type：feat / fix / refactor / docs / test / chore / perf / ci）
- 描述讲**为什么**，不讲做了什么（diff 自己会说）
- 不 `git add -A`；按文件加，防误提交 `.env`
- 不 `--amend` 已发布的 commit；新建 commit
- 不 `--no-verify` 跳 hook；hook 红了修根因

## 反模式清单

- "我会努力写出干净的代码" / "你是专家" 这类话术 → 删
- 复述 DRY / SOLID 教学 → Claude 已经知道，省 token
- "为以后扩展预留" → YAGNI
- `if (true) { ... }` / 永远不触发的 catch → 删
- 大段被注释掉的代码 → 删（git 历史里有）
- 加 `// TODO` 但不开 issue → 要么做要么 ticket，不挂空号

## 何时停下问用户

不确定 / 多种走法 / 影响其他功能 / 跨模块 → **先问后做**，别猜。
问的时候给候选方案和取舍，不是开放式 "你觉得呢"。

## 与其他规则的关系

- 语言层细节（TS strict、Python typing、Go pointer receiver 等）→ 按文件类型自动加载 `~/.claude/rules/${lang}/`
- 安全 / 性能 / 测试深规则 → `~/.claude/rules/common/{security,performance,testing}.md`（按需调）
- 本文件 = **不论什么语言、不论什么场景都要遵守的最小子集**
