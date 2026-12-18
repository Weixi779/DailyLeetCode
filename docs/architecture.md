# Swift 刷题工程架构

2026-12-18 · 根 Swift Package 已接入宏、104、88、1 三道练习题、[LeetCodeAPI](problem-intake.md#leetcodeapi)、[生成器 CLI](problem-intake.md#cli) 和[三个 Xcode 命令](problem-intake.md#xcode)，旧工程已[归档](../Archive/README-CN.md)。下文描述目标工作流，当前可用能力见 [README](../README-CN.md)。

**一道题一个父 Suite，每次重刷一个嵌套 Suite，每种解法一个函数。** 首刷直接写在题目类型里。重刷保留官方 Swift 函数签名，所有轮次共享同一份样例。

## 谁来准备题目

日常在 Xcode 里直接运行 **DailyProblem**，无需输入日期、题号或复制链接。手动打开生成的题面和 Swift 草稿即可。Xcode 也保留按题号或链接拉题、按题号重刷的入口，见 [编辑器交互](problem-intake.md#xcode)。

批量准备、按链接取题和整理复习计划交给 AI 通过同一个 [CLI](problem-intake.md#cli) 完成。人在终端或 SSH 中也可以直接调用。题目选择和进度记录由人或 AI 维护，生成器负责把明确的题目清单落到本地。

## 题目身份与题单

**题号用页面上的 `questionFrontendId`，用 `titleSlug` 核对是否同题。** 题目目录、Suite、CLI 参数和题单统一使用展示题号。查重只看新题库。旧脚手架曾把 1480 的内部 `questionId` 当作 1603 使用，归档中的同名文件不占用新题号。见[新旧题号核对](problem-intake.md#新旧题号核对)。

**只有生成器负责创建 Round。** 普通拉题复用已有题。用户明确要重刷时，AI 和 Xcode 调用同一个生成器，从本地官方模板追加空白轮次。每日一题重复命中时遵循[同日复用规则](problem-intake.md#每日一题)。加入题单本身不会创建新轮次。

**`Plans/` 只引用题目。** 例如 `Plans/Interview-2027.md` 可以分成必刷 50 题和提高 50 题，用 Markdown 复选框链接到共享题面，如 `- [ ] [104 · 二叉树的最大深度](../Problems/LT0104/Problem.md)`。同一份计划按题目身份去重，不同计划各自记录进度。未落地的题先链接平台。计划目录不保存题面、示例、草稿或旧解。

## 默认不透露解法

备题时只提供官方作答所需的信息。判断一个类型是否该出现，先看它是平台交给选手使用的类型，还是选手需要自己设计的内容。

- 保留题面正文、图片、公开示例及解释、约束、官方 Swift 签名和平台提供的类型。正文中标为「提示」的输入范围也要保留。独立的解题提示、算法标签、相关题目、历史答案和 AI 建议默认不展示。
- 仅在题目需要时使用平台定义的节点。通用 `TreeNode`、`ListNode` 放在共享库，题目专属的官方 `Node` 留在该题作用域。构造和读取示例所需的转换放在测试侧。详见[节点与测试辅助能力](leetcode-kit.md#节点与测试辅助能力)。
- 例如 146 的草稿保留官方 `LRUCache` 类和方法签名。内部存储、辅助类型、字段名和实现由练习者决定。即使空类型、文件名或注释也可能透露思路。
- 自动转换不了的公开示例保留原文，标明哪些还没有可执行断言。练习者可以自行补充，需要时再请 AI 帮忙。备题、重刷和刷新都遵循同一边界。

## 第一次做 104

通过 CLI 或 Xcode 给出题目链接。工具生成题面和带有 Swift 函数签名的草稿。首次打开时，编辑文件如下。

```swift
import LeetCode
import Testing

@Suite("104 · 二叉树的最大深度")
struct LT0104 {
    @Solution
    func maxDepth(_ root: TreeNode?) -> Int {
        unimplemented()
    }
}
```

首刷和重刷都用 `unimplemented()` 占位。点首刷文件中 `@Suite` 左侧的菱形，运行 104 所有轮次的已实现解法。通过时看绿勾，失败时看哪种解法、哪个输入、实际和预期各是多少。每次直接调用 `maxDepth`，它只计算深度。

| 想做的事 | 入口 | 范围 |
| --- | --- | --- |
| 整题验证 | `LT0104.swift` 的父 Suite 菱形 | 首刷和所有重刷 |
| 重刷验证 | `LT0104+Round2.swift` 的子 Suite 菱形 | 只跑第二轮的解法 |
| 单独调试 | Test Navigator 中对应解法的测试 | 这个函数的共享样例 |
| 提交 Git 前回归 | `⌘U` | 当前 Scheme 的 Test Plan 所选目标 |

日常点当前文件里的菱形。提交前在当前 `LeetCode-Package` Scheme 下用 `⌘U` 回归，核对测试范围是否覆盖 `Problems` 和 `Tests/` 下的基础设施测试。任何本地测试都不触发线上提交。

## 未作答的解法自动跳过

当函数体只有 `unimplemented()` 时，[`@Solution` 的展开规则](leetcode-kit.md#未作答占位)让 Swift Testing 跳过这一份实现。批量拉题后，未作答的题不会让回归失败，也不计入通过数。替换占位调用后直接点原来的菱形，无需手动启用、注册或修改测试。写错的实现正常报错。

Xcode 27.2 的 104 实验中，菱形显示上一次运行的结果。刚替换占位时仍然可以点击灰色菱形。

| 运行情况 | 题目 Suite 菱形 |
| --- | --- |
| 尚未运行 | 空心 |
| 全部跳过 | 灰色弯箭头 |
| 有断言失败 | 红色叉号 |
| 全部通过 | 绿色对勾 |
| 旧解通过，新解跳过 | 绿色横杠，具体状态见 Test Navigator |

## 本地跑示例，最终由 LeetCode 判题

首次拉题时，工具自动提取题面里的公开示例，核对输入和预期输出，生成本题共享的 Swift Testing 断言。不下载隐藏用例。之后点菱形只读本地数据，自己补的反例也一起跑。

本地默认用 `#expect(actual == expected)` 比较。绿勾只表示本地样例通过。多解或顺序不同可能导致合法答案标红，此时可以直接查看实际值和预期值，提交到 LeetCode 确认。**算法正确性以 LeetCode 的提交结果为准。** 本地不复刻平台判题规则，也不要求接入自动提交。

## 重刷与多解

同一轮尝试另一种思路时，直接在当前类型里增加带 `@Solution` 的方法，例如 `bfs`。方法名在当前类型内区分解法，签名要能传给共享的 `verify`。

想从空白开始时，用 `leetcode retry 104` 或 Xcode 的 `RetryProblem`。生成器从本地模板新建 `LT0104+Round2.swift`。只打开这个文件和 `Problem.md` 就能写题、点菱形，无需打开旧解。

```swift
import LeetCode
import Testing

extension LT0104 {
    @Suite
    struct Round2 {
        @Solution
        func maxDepth(_ root: TreeNode?) -> Int {
            unimplemented()
        }
    }
}
```

首刷始终保留 `LT0104.swift`，不加 `Round1`。后续依次用 `Round2`、`Round3`，编号不补零，不绑定年份。每轮直接嵌套在 `LT0104` 下，彼此并列。函数名、辅助方法和成员变量都可以跨轮次复用。

菱形来自显式声明的 `@Suite`。点 `Round2` 不会执行首刷或 `Round3`，即使旧解断言失败，本轮仍可独立通过。整个测试 Target 仍需能编译。见[跨文件实验记录](leetcode-kit.md#跨文件嵌套-suite)。

## 一道题保存什么

以下是建议的物理布局。第一次只生成题目和验证所需的内容，重刷文件和笔记按需出现。

```text
Problems/LT0104/
├── Problem.md              官方题面、来源、原始 Swift 模板
├── LT0104.swift            题目 Suite 和第一份解法
├── LT0104+Examples.swift   共享验证和样例
├── LT0104+Round2.swift     第二轮，子 Suite Round2
├── LT0104+Round3.swift     第三轮，子 Suite Round3
└── Notes.md                可选，自己的思路和复盘
```

- `Problem.md` 只在首次生成或用户明确刷新时写入。刷新只更新这份文件里的官方题面、来源和 Swift 模板。
- `+Examples.swift`、首刷和各轮解法文件从创建起就归作者所有，即使从未编辑也不覆盖。笔记同样由作者维护。平台签名或示例变化时，由作者自行处理或请 AI 协助，不做自动合并。
- 测试输入与预期共同构成样例。新发现的反例加在本题验证处，所有实现下次运行时都会覆盖它。一次重刷无需重新拉题。
- 各轮共享题目类型下的验证代码和节点定义。不同题使用不同的顶层名字。题目专属的官方定义只存一份，所有 Round 都能使用。

## 一个 Swift Package

根清单采用 Swift tools 6.2、Swift 6 语言模式和 macOS 14 部署目标。Phase 1 使用 Swift 6.4.2 验证，SwiftSyntax 固定为 604.0.0。以下是目标布局。

在 Xcode 打开仓库根目录的 `Package.swift`。新结构无需单独的 `.xcodeproj` 或 `.xcworkspace`。日常写题进 `Problems/`，维护基础设施才进 `Sources/` 和 `Tests/`。

```text
Leetcode-Weixi/
├── Package.swift
├── Problems/                 Swift Testing 题库
│   ├── LT0088/
│   └── LT0104/
├── Plans/                    可选的 Markdown 复习计划
├── Plugins/                  Xcode 命令入口
│   ├── DailyProblem/
│   ├── OpenProblem/
│   └── RetryProblem/
├── Sources/
│   ├── LeetCode/
│   ├── LeetCodeMacros/
│   ├── LeetCodeAPI/
│   ├── LeetCodeCLI/
│   └── LeetCodeGenerator/
└── Tests/                    宏、取题与生成器自身的测试
```

同一个清单声明库 `LeetCode`、同一 Target 构建的两个可执行产品 `leetcode` 和 `LeetCodeCLI` 以及 Xcode 命令插件。插件只传递参数，文件生成逻辑只维护一份。题库本身是测试 Target，直接指定路径即可。

```swift
.testTarget(
    name: "Problems",
    dependencies: ["LeetCode"],
    path: "Problems"
)
```

实线表示编译依赖，虚线表示写入本地文件。生成器和宏共用一份 SwiftSyntax 依赖声明。

```mermaid
flowchart LR
    P[Problems] --> L[LeetCode]
    L --> M[LeetCodeMacros]
    M --> S[SwiftSyntax]
    X[DailyProblem / OpenProblem / RetryProblem] --> C[LeetCodeCLI]
    C --> G
    G[LeetCodeGenerator] --> A[LeetCodeAPI]
    G --> S
    G -. "生成题面、解法草稿和测试" .-> P
```

| Target | 职责 |
| --- | --- |
| Command Plugin 各入口 | 调用同一生成器。每日一题无需用户参数，指定题和重刷使用显式参数 |
| Problems | 题目、解法、示例断言、个人反例，由 Swift Testing 发现 |
| LeetCode | [共享节点、测试辅助方法和宏声明](leetcode-kit.md) |
| LeetCodeMacros | 编译期生成调用本题 `verify` 的测试入口 |
| LeetCodeAPI | [提供面向 Swift 的题目数据](problem-intake.md#leetcodeapi)，隔离平台字段和 HTML 解析 |
| LeetCodeCLI | 进程入口，调用生成器的命令处理函数 |
| LeetCodeGenerator | [解析官方 Swift 模板，创建、重刷和刷新题目](problem-intake.md#leetcodegenerator)，处理文件冲突 |

**最小工程实验。** 在 Xcode 27.2 环境中，`xcodebuild` 直接从临时 Package 根目录运行，使用自动生成的 `LeetCode-Package` Scheme 筛选 `Problems/LT0104`，Swift Testing 实际执行 1 项测试。同次实验的 `LeetCode` 库 Scheme 没有测试动作。在题解中放入编译错误后，单独构建生成器产品成功。Phase 3 加入可执行产品后，已在 `LeetCode-Package` Scheme 下验证四个测试 Target。Phase 4 验证了三个插件。生成后导航器自动发现文件，手动打开后即可点 Suite 菱形。

取舍很具体。单个测试 Target 可以省去注册表、当前题目状态、动态修改工程文件和按题切换 Scheme。代价是别的题有编译错误时，这一题也跑不起来。新建草稿要能编译且明确显示未完成，不能把空实现算作通过。禁用测试也无法绕过编译错误。

## 旧工程归档，新工程从零开始

启用新工程时整体归档旧 Xcode 工程、DailyLeetCode、独立 LeetCodeAPI 和历史题解，保留 Git 历史供主动查阅。新 Package 独立构建，不扫描或迁入旧题库，不继承旧轮次、注册表和练习进度。

即使以前做过 104，新题库第一次遇到它仍生成 `Problems/LT0104/LT0104.swift`。下一次明确重刷才新增 `LT0104+Round2.swift`。每日一题和批量备题也只看新题库。

新题通过 Swift Testing 自动发现，无需注册、实现 `LeetCodeTask.run()` 或维护 `isEnabled`。优先打通 CLI 和 Xcode 每日一题、指定题与重刷入口。在线提交可独立建设，也可以继续在网页提交。

## 落地验收

| 场景 | 判据 |
| --- | --- |
| 每日一题 | 从 Xcode 无参数执行，按中国站当日记录生成。同日再次执行不重复创建，不改动已写代码 |
| 归档隔离 | 旧库写过 104，新库首刷仍生成 `LT0104.swift`。归档的 `LT1603` 不影响新库分别创建 1480 和 1603 |
| 手动刷新 | 官方签名和示例变化后，只有 `Problem.md` 更新。未编辑的验证文件、手写反例、各轮解法及笔记内容均不变 |
| 批量准备 | 88、1672、104、452、3110、104 去重为五题。只为明确要求重刷的已有题各追加一轮，旧解不变。计划中只有链接与进度，失败项可单独重试 |
| 104 首刷 | 占位时点 Suite 显示跳过。替换函数体后直接点同一菱形，验证两组公开示例，手动补充空树后一起运行，普通调用不触发测试 |
| 104 加第二种解法 | 故意只改错 BFS，整题失败，单独运行 DFS 通过。再修正，整题通过 |
| 104 跨文件重刷 | 三轮都叫 `maxDepth`。首刷故意写错，点第二轮只跑 1 项并通过，点父 Suite 跑 3 项且仅首刷失败 |
| 452 重刷 | 离线获得空白函数，旧答案和自补反例都保留。刷新题面后反例仍执行 |
| 1、88、15 | 分别检查多参数分组、调用后数组和嵌套数组。15 的结果顺序不同时显示差异，不做自动排序 |
| 146 | 保留官方类骨架、操作序列和输出，不预建内部节点或存储字段。未生成断言时明确提示 |
| 工程隔离 | 题解编译失败时仍可拉题。离线本地验证不需要账号，也不发起力扣请求 |

[第 3500 题的真实拉取与同日复用实验](problem-intake.md#2026-12-18-xcode-实验)已在临时包跑通。Xcode 验收以文件出现在导航器、可手动打开并运行测试为准。无需打开终端、切换 Scheme 或先编译题解。自动打开、定位光标与分屏作为可选优化。

[早期评审与实验](practice-design.md) · [Gemini 独立设计原文](gemini-design.md)
