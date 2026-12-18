# Swift 刷题工程架构

[日常操作](../README-CN.md) · [AI 协作](../AGENTS.md) · [工程](../LeetCode.xcodeproj) · [Package.swift](../Packages/LeetCode/Package.swift)

**一道题一个目录。题面和示例共享，每轮只新增一份解法。** 日常写题只需要打开 `Problems/`。旧工程留在 [.archive](../.archive/README-CN.md)，不参与编译、查重或轮次计算。

## 重刷与多解

以 [104](../Problems/LT0104/Problem.md) 为例，首刷直接写在 [LT0104.swift](../Problems/LT0104/LT0104.swift) 的 `@Suite struct LT0104` 里。同轮的不同解法用不同函数名，各标一个 `@Solution`。

重刷从本地题面末尾的 Swift 模板生成 `LT0104+Round2.swift`，在 `extension LT0104` 里声明嵌套的 `@Suite struct Round2`。函数可以沿用原名。轮次从 2 开始，取已有最大值加一。只需打开新文件，父 Suite 跑所有轮次，嵌套 Suite 只跑当前轮。所有题共用一个测试 Target，编译错误会影响其他题。

[SolutionMacro](../Packages/LeetCode/Sources/LeetCodeMacros/SolutionMacro.swift) 为每个实例方法生成独立的 Swift Testing 测试。测试调用题目共享的 [verify](../Problems/LT0104/LT0104+Examples.swift)，每次调用解法都新建实例。普通调用保持原函数行为。函数体只有 `unimplemented()` 时，生成的测试自动跳过。替换占位即可运行。

## 默认不透露解法

- [LeetCode](../Packages/LeetCode/Sources/LeetCode) 保持平台的 TreeNode 和 ListNode 接口。题目专属类型按官方声明补充。设计题只生成平台要求的类和方法，内部结构留给练习者。
- [Examples](../Packages/LeetCode/Sources/LeetCode/Examples.swift) 在测试侧转换节点。读取返回值时按对象身份检测重复引用，遇到链表环、树环或共享子节点就停止并报告测试失败。
- [ExamplesRenderer](../Packages/LeetCode/Sources/LeetCodeGenerator/ExamplesRenderer.swift) 只为能配对且可直接比较的公开示例生成断言。原地修改按平台指定的输出参数读取。数组按原顺序比较。设计题操作序列、特殊引用关系、含糊的输出留给手写测试。最终以力扣判题为准。

## 取题和文件归属

[LeetCodeAPI](../Packages/LeetCode/Sources/LeetCodeAPI/LeetCodeClient.swift) 匿名访问力扣中国站，隔离 GraphQL 和 HTML，只返回 [Swift 题目数据](../Packages/LeetCode/Sources/LeetCodeAPI/Problem.swift)。题号采用页面展示的正整数 `questionFrontendId`，用 `titleSlug` 核对来源。公开输入与题面中的输出唯一匹配时才采用。没有隐藏用例。

题目目录本身就是本地题库。按题号直接定位 `LTxxxx/`，按链接查询和列举题目时由 [LocalProblem](../Packages/LeetCode/Sources/LeetCodeGenerator/LocalProblem.swift) 读取题面核对来源。[Command](../Packages/LeetCode/Sources/LeetCodeGenerator/Command.swift) 负责批量去重和查询每日一题。[ProblemGenerator](../Packages/LeetCode/Sources/LeetCodeGenerator/ProblemGenerator.swift) 只负责首刷、追加轮次和刷新题面。

[Template](../Packages/LeetCode/Sources/LeetCodeGenerator/Template.swift) 用 SwiftSyntax 提取声明，丢弃远端实现。保留 `Problem.md` 首行的来源链接和末尾 Swift 代码块，供离线查重和重刷使用。

| 操作 | 已有文件如何处理 |
| --- | --- |
| fetch | 首次按题生成。缺少可用模板时只保存题面。重复拉取复用原文件，缺少共享示例文件时提示手动确认 |
| retry | 离线追加空白轮次，保留全部旧解和手写反例。轮次名称冲突或共享验证签名不兼容时停止写入 |
| refresh | 只替换题面和官方模板。已有 Swift 文件、测试和笔记由作者维护 |
| daily | 按上海日期核对中国站当日记录。按普通拉题处理，已有题直接复用并提示，不记录日期或自动追加轮次 |
| list | 列出有效题目，单独警告无法读取的题目目录 |

批量取题先按题号或链接中的 slug 去重，解析后再按题号和来源合并。单题失败后继续处理其余输入，最后返回非零退出码。可选的 `Plans/` 只存 Markdown 链接和进度，加入计划不触发重刷。

## Xcode

[LeetCode.xcodeproj](../LeetCode.xcodeproj) 只有一个无宿主的 macOS 单元测试 Target `Practice`。Xcode 同步 `Problems/` 文件夹，新增 Swift 文件自动参与测试。Debug 和 Release 都用 `EXCLUDED_SOURCE_FILE_NAMES = *.md` 让题面在导航器可见，同时避免同名资源复制冲突。无需逐题编辑工程文件。

本地 Package 只构建基础设施，不扫描题库。工程和独立 Package 各有一份 SwiftPM 依赖锁，升级 SwiftSyntax 时一起验证。[scripts/leetcode](../scripts/leetcode) 用 `--package-path` 选择包，用 `--root` 指定仓库目录。

三个 [Command Plugin](../Packages/LeetCode/Plugins) 都通过 [LeetCodeCLI](../Packages/LeetCode/Sources/LeetCodeCLI/main.swift) 调同一个[命令实现](../Packages/LeetCode/Sources/LeetCodeGenerator/Command.swift)。SwiftPM 按 Target 名查找工具，保留同名产品 `LeetCodeCLI` 和短命令 `leetcode`。测试直接依赖生成器模块。

从 Project 根节点运行插件时，`XcodeCommandPlugin` 传入当前工程目录，插件申请工程写入权限。DailyProblem 和 OpenProblem 还请求任意主机的 443 和 7897 端口，分别用于 HTTPS 和本机代理。其他代理端口可用 CLI。RetryProblem 只申请写入权限。

从仓库根目录直接运行 `./scripts/leetcode`。如果从仓库根目录用 SwiftPM 调插件，包目录的写入权限不覆盖外层的 `Problems/`，需额外授权。例如 `swift package --package-path Packages/LeetCode plugin --allow-writing-to-package-directory --allow-writing-to-directory "$PWD/Problems" retry-problem 104`。从 Xcode 工程运行无需这一步。

## 历史记录

[早期评审](history/practice-design.md) · [Gemini 提案](history/gemini-design.md) · [宏与菱形实验](history/leetcode-kit.md) · [取题与插件实验](history/problem-intake.md)
