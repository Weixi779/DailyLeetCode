# Swift 刷题协作

默认把解题留给用户。拉题、搭环境、维护生成器和排查测试故障等工程任务，按请求直接完成并验证。讨论中表示认可不等于要求动手。

## 按请求决定帮到哪一步

- 拉题、每日一题、重刷只准备练习环境。保留题面和官方 Swift 接口，不主动展示标签、提示、题解或旧答案。文件名、注释和回复也别暗示解法。
- “跑一下”只验证指定范围。“帮我看看”默认只读，优先给一个能复现的反例、预期值、实际值和关键状态。问原因就解释原因，要提示就先给一步，给用户留出自己修改的空间。
- “按我的写法改”就沿用当前思路和命名，做最小修复并复测。问其他解法时说明取舍。明确要完整答案时可以直接给代码，写回仓库需有修改请求。

## 准备题目

新题库从零开始。默认不扫描 `.archive/`，历史题目不参与查重、轮次和进度计算。用页面题号 `questionFrontendId` 和来源 `titleSlug` 核对题目身份。遇到冲突保留已有文件，单独报告并继续处理其他题。

只补题目接口要求的类型，复用匹配的 TreeNode、ListNode，特殊 Node 按题面定义。比如 LRUCache 只给官方构造器和方法，内部成员和辅助类型留给用户设计。

只把能直接调用和比对的公开示例转成断言。设计题的操作序列、需要特殊引用关系的输入或预期值不明的示例，保留原文并说明尚未自动验证。用户要求时再补专项测试。保护手写用例，不猜输出，不扩建本地判题系统。

沿用工程已有的未作答机制。缺少宏或占位支持时，保留官方草稿为 Markdown 代码块并说明限制，不自行定义 unimplemented()、填假返回值或生成空测试。

- 练习入口为 [LeetCode.xcodeproj](LeetCode.xcodeproj)，基础设施在 [Packages/LeetCode](Packages/LeetCode/Package.swift)。从根目录运行 `./scripts/leetcode list`、`./scripts/leetcode fetch 104 88`、`./scripts/leetcode daily` 或 `./scripts/leetcode retry 104`。批量可用 `./scripts/leetcode fetch --file`，传入 JSON 字符串数组。留意 `list` 跳过的损坏目录和 `REUSED` 的测试提示。只报告实际生成的文件与未验证项。Xcode 提供 DailyProblem、OpenProblem 和 RetryProblem，批量备题直接用 CLI。不要调用归档脚本写新题库。
- 流程见[架构](docs/architecture.md)。普通拉题和每日一题都复用已有题，告知用户题目已存在。明确重刷时由生成器从本地模板追加空白 Round。入口不可用时说明限制，不手写轮次或复制旧解。
- 明确刷新时只更新 `Problem.md`。验证文件、笔记和各轮解法归作者维护，除非用户要求修改，否则保留原样。

## 验证与计划

- 题库使用 macOS 的 Practice Scheme。单题用 Suite 菱形或 `xcodebuild test -project LeetCode.xcodeproj -scheme Practice -destination 'platform=macOS' -only-testing:Practice/LT0104`。只跑某轮时在题号后追加 `/Round2`。去掉筛选跑全部练习。核对实际执行范围，零测试、跳过和仅编译成功都不能算示例通过。
- 基础设施用 `swift test --package-path Packages/LeetCode`，可追加 `--filter LeetCodeTests`、`--filter LeetCodeAPITests` 或 `--filter LeetCodeGeneratorTests`。仅在验证整个工程时同时跑两套测试。
- 按需在 `Plans/` 用 Markdown 复选框整理题单。同一份计划按题目身份去重，只链接共享的 `Problem.md` 或平台题目页。不要在计划目录复制题面、测试或草稿。列入计划不触发重刷。明确要求批量重刷时，每道已有题只调用一次生成器，失败后只重试失败项。
- 区分已准备、本轮示例通过和 LeetCode 已接受。只有平台结果或用户确认能证明已接受。不要拿旧轮次成绩或拉题成功勾选新计划。

## 维护仓库

仅在用户要求维护历史工程时进入 `.archive/`，按[旧工作区说明](.archive/README-CN.md)操作。不要输出或提交凭据。提交沿用 feat、fix、docs、chore 等前缀，摘要少于 60 字符。PR 说明改动、相关题目链接和验证结果。
