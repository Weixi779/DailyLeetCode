# Gemini 独立设计原文

历史讨论，保留原始提案供对照。当前方案见 [Swift 刷题工程架构](../architecture.md)。

会话 `842da436-6dad-4e1f-9fbd-23c686dd38f5` · Gemini 4 Neon (High) · 2026-12-17

新会话里只给了下方的需求。未附仓库源码和已有评审稿。以下保留 Gemini 的回答，代码、性能估计和 Xcode 行为均为方案设想，未经本仓库验证。

## 第一轮提问

> 想请你作为独立的设计者，聊聊你会怎么设计我整个 Swift 刷题工程。请先自由讲你的想法，给出你自己愿意长期用的方案，中文回答。我是 Apple 平台开发者，在 Xcode 里用 Swift 做力扣中国站的题，已经积累了几年题解，也有自己写的拉题工具。希望在编辑器里很自然地完成拿题、写代码、点一下用 Swift Testing 验证题目样例、主动提交和看反馈，过程中不用切终端。平时写题只想看到跟题有关的内容，维护工具时才想看工具。经常会重做同一道题，可能是几年后，也可能今天再做一次或者每日一题重复了。希望保留过往实现又不会提前看到答案，一题也可以写多种解法，题面和测试能共享。你觉得整个工程该长什么样？有你觉得我没想到的地方也尽管说。现在只聊设计，请直接根据这段话回答，不读取本地文件或修改工程。

如果我从零为自己设计一套**能长期用上三五年、全流程留在 Xcode 里**的力扣中国站 Swift 刷题工程，我不会把它当成“一堆 `.swift` 文件 + 一个脚本”，而是会按一个**微型双层工程**来设计。

下面是我自己愿意长期用的完整方案，包括整体结构、Swift 代码组织、Xcode 零终端交互流，以及几个长期使用一定会撞上的隐蔽坑。

---

## 一、先定四条核心设计原则

1. **以“题”为中心，而不是以“日期”为中心**
   题面、测试样例、特殊判题逻辑都属于“这道题”的长期资产；“某年某月某日的一次作答”只是挂在这道题下面的一条记录。这样跨年重做、同一天再做、每日一题重复，都能天然共享题面和测试。
2. **防剧透靠“结构隔离”，不靠“自觉不看”**
   只要历史代码和当前代码在同一个目录展开、或者暴露在自动补全里，重做时就一定会扫到一眼被剧透。防剧透必须是工作区的默认态。
3. **写题态与维护工具态彻底物理分屏**
   刷题时打开的工程视图里，**完全看不到**工具源码；维护拉题/提交工具时，打开另一个独立入口，享受完整的 SwiftPM 开发和单测体验。
4. **本地测试与远程提交必须在触发机制上硬隔离**
   验证样例是高频、离线、毫秒级动作；提交是低频、有副作用的网络动作。绝不能因为习惯性按了 `⌘U` 就把半成品代码误提交到力扣污染记录。

---

## 二、整体仓库结构与“双入口”隔离

单个 Git 仓库统一管理，但提供两个完全不同的 Xcode 入口：

```text
LeetCode/
├── Solve.xcworkspace          # 平时刷题只开它（只暴露当前活跃题，看不到 Tooling 源码）
├── Tooling/                   # 独立 Swift Package（维护工具时直接开 Tooling/Package.swift）
│   ├── Package.swift
│   ├── Sources/
│   │   ├── LeetCodeCore/      # 拉题、GraphQL/REST、Keychain 登录、模板生成、SwiftSyntax 代码抽取、提交
│   │   └── LeetCodeDesk/      # 极简 macOS SwiftUI 操作浮窗（供 Solve 的 ⌘R 唤起）
│   └── Tests/
│
├── Problems/                  # 所有题目的永久物理家园（永不挪动路径，Git 历史稳定）
│   ├── 0001-0099/
│   │   └── 0001-two-sum/
│   ├── 0100-0199/
│   │   └── 0146-lru-cache/
│   ├── LCR/                   # 力扣中国站特有的剑指 Offer / LCR / LCP / 面试题分桶
│   ├── LCP/
│   └── Interview/
│
├── Shared/                    # LeetCodeKit：ListNode/TreeNode/构造器/无序比较等公共测试基础设施
├── Legacy/                    # 你过去几年积累的老题解（保留编译或只读归档，不强迫一次性迁移）
└── .leetcode/                 # 本地状态（当前活跃题列表 active.json、提交历史统计等，不含 Cookie）
```

### 为什么平时看不到工具？
* `Solve.xcworkspace` 里**不引入 `Tooling` 源码工程**。`Tooling` 编译出的可执行产物（或轻量本地二进制）作为 `Solve` 的 Run Action 被调用。
* 平时刷题你打开 `Solve.xcworkspace`，左侧导航栏干干净净，只看到**当前正在做的 1~N 道题**和折叠的 `Shared/`；想改拉题解析器或提交逻辑时，直接打开 `Tooling/Package.swift`，眼前全是干净的工具工程代码，没有几百道题的噪音。

---

## 三、单道题的内部设计与 Swift 组织方式

这是整个设计最核心的地方：如何同时满足**共享题面、共享测试、保留过往实现、一题多解、不提前剧透、提交时无痛抽出纯 `class Solution`**？

### 1. 单题目录解剖

```text
Problems/0001-0099/0001-two-sum/
├── README.md                  # 纯官方题面镜像（只读，绝不混写个人思路！）
├── Spec.swift                 # 共享契约（Solver 协议）+ 样例数据（官方样例 + 回归用例）
├── Tests.swift                # 共享验证逻辑（含顺序无关、浮点误差、链表/树转换等判题逻辑）
├── Notes.md                   # 个人复盘/思路/复杂度笔记（与题面严格分离，防剧透）
└── Attempts/                  # 历次实现（重做时在 Xcode 导航栏中隐藏，绝不自动展开）
    ├── 20240525.swift
    ├── 20261217.swift
    └── 20261217_2.swift       # 当天重做或第二种解法
```

### 2. Swift 代码怎么写才既不冲突、又能共享测试、又像原生力扣？

核心技巧是：**命名空间嵌套 + 协议事后追溯遵循 + 代码边界标记**。

**`Spec.swift`（拉题时自动生成一次，长期共享）：**
```swift
enum P0001 {
    protocol Solver {
        init()
        func twoSum(_ nums: [Int], _ target: Int) -> [Int]
    }

    struct Case: Sendable, CustomTestStringConvertible {
        let name: String
        let nums: [Int]
        let target: Int
        let expected: [Int]
        var testDescription: String { name }
    }

    /// 拉题自动生成（刷新题面时可安全覆盖）
    static let sampleCases: [Case] = [
        .init(name: "示例 1", nums: [2, 7, 11, 15], target: 9, expected: [0, 1]),
        .init(name: "示例 2", nums: [3, 2, 4], target: 6, expected: [1, 2]),
    ]

    /// 自己补的边界用例 & 提交 WA 后沉淀的回归用例（永不被拉题覆盖）
    static let extraCases: [Case] = []

    static var allCases: [Case] { sampleCases + extraCases }
}
```

**`Tests.swift`（共享判题逻辑，一道题只写一次）：**
```swift
import Testing

extension P0001 {
    static func verify(
        _ solverType: any Solver.Type,
        case c: Case,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        let actual = solverType.init().twoSum(c.nums, c.target)
        // 例如题目允许任意顺序返回，在这里统一处理一次，以后每次重做直接复用
        #expect(actual.sorted() == c.expected.sorted(), sourceLocation: sourceLocation)
    }
}
```

**`Attempts/20261217.swift`（你真正打开写题的文件，完全干净无剧透）：**
```swift
import Testing

extension P0001 {
    enum A20261217 {
        // @lc code=start
        class Solution {
            func twoSum(_ nums: [Int], _ target: Int) -> [Int] {
                <#code#>
            }
        }
        // @lc code=end
    }
}

// MARK: - Test Harness（模板自动生成，写题时不用碰）
extension P0001.A20261217.Solution: P0001.Solver {}

@Suite("0001 两数之和 · 20261217")
struct P0001_A20261217_Tests {
    @Test(arguments: P0001.allCases)
    func verify(_ c: P0001.Case) {
        P0001.verify(P0001.A20261217.Solution.self, case: c)
    }
}
```

看看这套写法一次解决了多少痛点：
* **零语法变形**：`// @lc code=start` 和 `// @lc code=end` 之间是 100% 原汁原味的力扣 `class Solution`，不需要加 `public`、不需要改类名、不需要手写转发胶水；设计题（如 `class LRUCache`）同理完全适用。
* **一题多解 / 多次重做零冲突**：每次尝试独立命名空间（`A20261217`、`A20261217_2`），互不打架；提交器用 SwiftSyntax（或标记边界）自动抽出 `code=start...end` 里的代码并自动反缩进上传，哪怕你在里面写了私有辅助结构体也会一并带上。
* **在当前文件直接点一下测样例**：Swift Testing 的 `@Test(arguments:)` 菱形按钮就在当前文件里，点一下就能看到每个样例独立的绿勾/红叉和可读中文标签（靠 `CustomTestStringConvertible`）。
* **四层防剧透**：
  1. 历史文件名只用日期序号（`20240525.swift`），**严禁把算法名写进文件名或类型名**（否则文件列表和自动补全都会剧透“哦，单调栈！”）；思路只写在文件注释或 `Notes.md`。
  2. `README.md` 永远只放原题题面，`Notes.md` 单独存放。
  3. **焦点编译机制**（见下文）：当前写题的 Target 里**根本不包含**历史的 `Attempts/*.swift`，不仅导航栏看不到，连 Xcode 的代码自动补全和 `⇧⌘O` 都不会弹出历史答案。
  4. 重复拉取已做过的题（或每日一题重复）时，工具绝不打开旧文件，而是复用 `README/Spec/Tests`，直接新建空白的 `YYYYMMDD.swift` 并自动在 Xcode 中定位打开；只在你 **AC 之后**，才提示你“你过去做过 2 次，要并排对比吗？”。

---

## 四、零终端的 Xcode 完整交互闭环

在 Xcode 里不切终端完成「拿题 → 写题 → Swift Testing 验证 → 主动提交 → 看反馈」，最容易踩的坑是把所有动作都硬塞进 `@Test`，结果手滑按 `⌘U` 触发误提交或重复拉题。

作为 Apple 平台开发者，我最愿意长期用的交互分工是 **充分利用 Xcode 本身自带的两个肌肉记忆按键：`⌘U` 与 `⌘R`**（全程停留在同一个 `Solve` Scheme，不需要切 Scheme，也不需要切终端）：

```text
  [ ⌘R 唤起内置轻量 SwiftUI 面板 ]          [ 编辑器写代码 ]          [ 点菱形 ◆ 或 ⌘U ]
   ├─ 一键拉「今日每日一题」                  打开自动生成的             Swift Testing 跑本地样例
   ├─ 输入题号 / 自动读剪贴板力扣链接  ──▶    20261217.swift     ──▶    秒出每个用例的 Pass/Fail
   ├─ 重做某题（新建空白尝试）                 专注写 Solution           纯离线，绝不误提交
   └─ 自动生成文件并在 Xcode 打开                                              │
                ▲                                                             ▼
                │                                                 [ 准备好了：按 ⌘R 主动提交 ]
                │                                                  ├─ 自动识别当前活跃题与活跃解法
                └────────── AC 后：一键对比历史 / 归档 ◀───────────  ├─ 实时展示判题结果、击败比例
                            WA 时：一键把失败用例写入 extraCases     └─ 记录本地提交历史
```

### 为什么我主推「`⌘U` Swift Testing + `⌘R` 内置 SwiftUI 极简浮窗」？
* **维护成本极低，体验降维打击**：你本来就是 Apple 平台开发者，一个 200~300 行的 macOS SwiftUI 小面板写起来极其顺手。按 `⌘R` 弹出（0.3 秒启动），按 `Esc` 立刻回到代码，焦点完全不散。
* **完美解决“拿题输入”和“提交反馈展示”**：
  * 拿题时你总得告诉工具要哪道题（每日一题 / 题号 / 刚从浏览器复制的力扣链接），浮窗可以自动检测剪贴板里的 `leetcode.cn/problems/...` 链接，直接按回车就拉下来并用 `xed` 在当前 Xcode 打开。
  * 提交反馈如果遇到长数组 WA 或编译错误，在 SwiftUI 面板里展示高亮 Diff、折叠超长输入、点一个按钮就把失败用例追加进 `Spec.swift` 的 `extraCases`，体验比在 Xcode Debug Console 里翻纯文本好太多。
  * 如果一题写了多种解法，面板里可以直接下拉选定要提交哪一个 `Attempt`，不会传错文件。
* **纯编辑器无弹窗的备选方案（也说清楚取舍）**：
  如果你更偏好**连浮窗都不要**，也可以在工程里加一个独立的 `Online` Scheme + 一个 `Desk.swift` 测试文件，把 `fetchDaily()`、`fetch(id)`、`submitCurrent()` 写成 `@Test` 靠点击菱形触发、把提交反馈打进 Xcode Test Report。缺点是每次拉题/提交要切一下 Scheme（防 `⌘U` 误触），且拿题改参数要手改代码里的字符串，略多一步操作。

---

## 五、你可能还没想到，但长期用非常关键的 6 个设计点

1. **题量涨到 1000+ 后的编译与测试速度（焦点 Target 架构）**
   * 如果所有历年题解都塞在同一个 Xcode Target 里，两三年后每次增量编译和 Swift Testing 扫描全部 `@Suite` 会越来越慢。
   * **解法**：物理文件永远留在 `Problems/` 不动，但 `Solve.xcodeproj` 由工具根据 `.leetcode/active.json` 轻量化维护（比如用 `XcodeProj` Swift 库毫秒级更新目标成员，不触发 SwiftPM 重解析）：
     * `Current` / `CurrentTests` Target 只挂载你**当前正在做的 1~3 道题**（且只挂今天的 Attempt，不挂历史 Attempts）。
     * 做完点一下「归档」，它从 `Current` 移除、归入 `Archive`（按年份或百题分模块），物理文件零移动、Git 历史零污染，同时 `⌘U` 永远保持**亚秒级**。

2. **力扣中国站的登录态与 Cookie 痛点**
   * 力扣中国站的 `LEETCODE_SESSION` 和 `csrftoken` 隔段时间就会失效，每次去浏览器 DevTools 抠 Cookie 是最劝退的事。
   * **解法**：凭证统一存 **macOS Keychain**（绝不进 Git 仓库）；在那个 SwiftUI 面板里顺手内嵌一个 `WKWebView` 登录页——检测到登录过期时点一下“重新登录”，你在里面正常扫码/短信登录力扣，面板自动从 `WKHTTPCookieStore` 抓取 Cookie 写入 Keychain。全程不碰浏览器、不碰终端。

3. **力扣中国站 Swift 编译器版本滞后 & 同名 `Node` 冲突**
   * **版本差**：本地 Xcode 往往是最新 Swift，而力扣中国站判题环境的 Swift 版本常落后 1~2 个大版本（某些新标准库 API 像较新的 `Collection` 方法或新语法会导致本地全绿、提交 Compile Error）。可以在提交前加一个轻量静态提醒（比如检测未删干净的 `print` 防超时/超输出限制、检测常见的力扣不支持语法）。
   * **`Node` 同名地狱**：力扣里链表 `ListNode` 和二叉树 `TreeNode` 算统一，但 `class Node` 在不同题里分别代表「N 叉树节点」「带随机指针链表」「带 next 指针二叉树」「无向图节点」，在同一个 Swift Module 里定义多个全局 `Node` 会直接编译报错。
   * **解法**：`Shared/LeetCodeKit` 里拆成 `NAryNode`、`RandomListNode`、`NextTreeNode`、`GraphNode`，在具体题目的 `extension PXXXX` 命名空间里用 `typealias Node = GraphNode` 局部映射，提交器抽取代码时只抽 `class Solution`，完全不影响力扣线上编译。

4. **不只是纯函数：力扣的 5 类特殊题型要提前预留模板**
   * 纯函数题（90%）：直接用上面的 `Solver` 协议。
   * **原地修改题**（`inout nums: [Int]`，如移动零、删除重复项）：`Spec.Case` 需要断言修改后的数组前缀和返回值两个维度。
   * **设计类题**（`LRUCache`、`Trie`、`MinStack`）：`Spec` 自动生成命令驱动的执行器，把力扣的 `["LRUCache","put","get"]` + `[[2],[1,1],[1]]` 直接翻译成强类型操作序列测试。
   * **带环/相交链表 & 序列化树**：`Shared/LeetCodeKit` 提供 `[1, 2, nil, 3]` 风格的字面量构建与带 `pos` 建环工具，避免每道树/链表题手拼节点。
   * **交互题 / 隐藏 API 题**（如 `isBadVersion`、`MountainArray`）：在 `Spec` 里提供本地 mock 协议或闭包注入。

5. **官方样例自动解析的“半自动兜底”**
   * 力扣中国站 GraphQL 返回的 `exampleTestcaseList` 只有输入，预期输出藏在富文本 HTML 里，老题格式五花八门，任何解析器都不可能 100% 完美解析全部 3000+ 道题。
   * **解法**：拉题时尽力自动生成 `sampleCases`，遇到解析不确定（比如复杂设计题或特殊输出格式）时显式插入 `#warning("请核对样例预期输出")` 而不是静默填错值；同时严格拆分 `sampleCases` 和 `extraCases`，保证日后刷新题面绝不冲掉你辛辛苦苦补的边界用例。

6. **已有几年历史题解的“懒迁移”策略**
   * 千万不要为了换新架构去手动重构过去几年的几百道老题，很容易在迁移途中消耗掉热情。
   * **解法**：老题整体保留在 `Legacy/` 里不动，工具写一个小索引扫描器建立 `题号 -> 历史文件路径` 的映射表。以后你重做某道老题、并且这次 AC 之后，面板顺手提示你“发现你在 2023 年做过这道题，要一键查看或归并进新目录吗？”。用这种**按需懒迁移**，零负担完成过渡。

---

这套方案里，我觉得最值得先和你对齐的三个设计取舍是：
1. **Xcode 里的操作入口**：你更喜欢 **`⌘U` 测样例 + `⌘R` 轻量 SwiftUI 面板**（零切 Scheme，拿题/提交/登录/看 WA diff 全集成），还是更希望**完全不要弹窗，全留在纯编辑器文件里**？
2. **老题解的态度**：把几年积累放进 `Legacy/` 按需懒迁移，还是你希望一次性全部迁移成新结构？
3. **重做同一道题时**：如果某题一天内写 2~3 种不同解法，你是习惯**每种解法一个文件**（方便防剧透和单独提交），还是习惯**同一天的多种解法写在同一个文件里**？

我们可以先就这几点聊聊你的偏好，等方向完全对齐了，我再来看你现有的仓库和拉题工具，给出具体的落地方案。

---

## 第二轮提问

> 补充一个背景，我在自己的 Swift 日志库里写过宏，愿意维护 Swift 宏，也完全接受把它用在这个工程里。这个信息会让你改变刚才的设计吗？请根据自己的判断谈谈，保留或修改都行。只聊想法，无需读写本地文件。

会改变设计，但**不是推翻大架构，而是把“写题文件的手感”和“几类高频痛点”直接拉高一个台阶**。

我的总体判断是：
* **不动的部分**：双入口隔离（`Solve` vs `Tooling`）、以题为中心的目录、防剧透结构、`Current/Archive` 焦点编译、`⌘U`（本地测试）+ `⌘R`（拉题/提交面板）的交互闭环——这些全部保留。因为 Swift 宏运行在编译器沙盒里，没有文件系统和网络权限，本就不该承载 IO 和副作用。
* **会改掉和升级的部分**：集中在 **Attempt 文件形态、设计题测试基础设施、算法调试体验、提交前静态检查** 这四块。

下面展开聊聊如果我有“随便写宏”这张牌，我会怎么微调刚才的设计，以及我会刻意克制哪些地方。

---

## 一、因为有宏，我会主动改掉/新增的 4 个设计

### 1. 彻底重构 Attempt 文件：去掉魔法注释，甚至可以干掉命名空间嵌套

刚才没用宏时，为了解决“多次重做 `class Solution` 重名”和“提交时定位代码”，我不得不引入两层命名空间嵌套 + `// @lc code=start` 注释 + 底部协议胶水：

```swift
extension P0001 {
    enum A20261217 {
        // @lc code=start
        class Solution { ... }
        // @lc code=end
    }
}
extension P0001.A20261217.Solution: P0001.Solver {}
```

有了宏以后，我直接改成 **`@Attempt` 宏 + `fileprivate class Solution`**（一解一文件的前提下）：

```swift
import LeetCodeKit

@Attempt(P0001.self, note: "一次遍历哈希")
fileprivate class Solution {
    func twoSum(_ nums: [Int], _ target: Int) -> [Int] {
        <#code#>
    }
}
```

看看这一个改动带来的连锁收益：
* **彻底摆脱多层缩进**：因为是 `fileprivate class Solution`，不同文件（不同日期、不同题目、同日不同解法文件）之间天然零命名冲突，写题时完全没有外层 `extension P0001 { enum A20261217 { ... } }` 的视觉噪音。
* **自动生成协议遵循**：`@Attempt` 作为 `ExtensionMacro`，自动在文件作用域补出 `extension Solution: P0001.Solver {}`（Swift 允许 `fileprivate` 类遵守 `internal` 协议）。
* **消灭 `// @lc code=start` 魔法注释**：`@Attempt` 本身就是语义级边界标记。提交器用 `SwiftSyntax` 扫描 `@Attempt` 修饰的 `Solution`（以及同文件里标了 `@Helper` 或私有辅助类型），剥掉宏属性后就是 100% 纯净的力扣提交代码。
* **附赠“编译期力扣静态检查”**：你在 Xcode 里写代码时，`@Attempt` 顺手就能对 `Solution` 的 AST 做轻量诊断——比如提示某个 API 是新版 Swift 才有、力扣中国站还没支持，直接以 Xcode 原生 Warning 标在对应行上，不等提交才报 Compile Error。

*(注：如果你习惯把同一天的多种解法写在**同一个文件**里，那就保留一层 `enum Approach1 { @Attempt(P0001.self) class Solution { ... } }`，宏照样能无缝工作。)*

### 2. 新增 `#trace(...)` 算法调试宏 + 提交时自动剥离（结合你写日志宏的经验）

刷 DP、DFS、回溯、滑动窗口时，有个非常真实的烦人体验：本地调 Bug 写了一堆 `print(...)`，测通了准备提交，还得手动一行行注释或删掉（否则力扣轻则拖慢耗时，重则直接 Output Limit Exceeded）；结果提交 WA 了，又得把 `print` 加回来。

既然你本来就写过 Swift 日志宏，这个能力放在刷题工程里简直是绝配：
* 写一个极轻量的表达式宏 `#trace(left, right, windowSum)`（或给递归函数挂 `@Trace`）：
  * **本地跑 Swift Testing 时**：展开为带变量名、行号、甚至递归缩进深度的结构化打印，看状态转移一目了然。
  * **点提交时**：提交器的 `SwiftSyntax` Rewriter **自动剥离所有 `#trace(...)` 调用**（或者在提交抽取时直接忽略它）。
* 效果就是：**本地调算法时随便打日志，提交时完全不用删日志**，哪怕提交完 WA 了，本地的调试埋点依然原封不动留着，直接继续调。

### 3. 用 `@DesignProblem` 宏彻底消灭“设计类题”的测试样板代码

像 `LRUCache`、`MinStack`、`Trie`、`SnapshotArray` 这类设计题，是本地写共享测试最痛苦的一类——因为力扣给的是两串动态调用序列：
```text
["LRUCache", "put", "put", "get"]
[[2], [1, 1], [2, 2], [1]]
```
没有宏时，每道设计题都得在 `Spec.swift` 里手写一大段 `switch op { case "put": ... }` 分发器。

有了宏之后，你在 `Spec.swift` 里只需要声明一个干干净净的协议：
```swift
@DesignProblem
protocol LRUCacheSpec {
    init(_ capacity: Int)
    func get(_ key: Int) -> Int
    func put(_ key: Int, _ value: Int)
}
```
宏自动帮你生成强类型的 `Command` 枚举和 JSON 序列执行器，支持直接喂力扣原始命令数组跑验证，还能在某一步断言失败时精准报出“第 4 步 `get(2)` 预期 `-1`，实际 `2`”。这类宏写一次，能覆盖所有设计类题，收益极高。

### 4. 用轻量字面量宏降低“复制力扣 WA 用例”的摩擦

力扣提交 WA 后给的失败用例经常是：
* 带 `null` 的树数组：`[1,null,2,3]`（Swift 里得手动把 `null` 改成 `nil`）
* 字符矩阵：`[["1","0"],["0","1"]]`（Swift 默认推断成 `[[String]]`，传给 `[[Character]]` 还得写类型标注）

可以配一两个极简的独立表达式宏（比如 `#tree("[1,null,2,3]")`、`#grid([["1","0"],["0","1"]])`），在编译期直接把力扣格式解析成强类型 Swift 构造代码，甚至在编译期校验括号和格式合法性。这样你从提交反馈里复制一个长用例贴进 `extraCases`，几乎零手改就能跑。

---

## 二、我会刻意克制的 3 个边界（不要为了用宏而用宏）

有能力写宏的人，最容易踩的坑是“过度魔法化”。以下三个地方我会刻意刹车：

### 1. 对「用 `@Attempt` 自动生成 `@Suite` / `@Test`」保持警惕
从语法上讲，`@Attempt` 作为 `PeerMacro` 完全可以把底部的 `@Suite` + `@Test(arguments: P0001.allCases)` 也一起生成了，让整个 Attempt 文件只剩 6 行代码，看起来极致优雅。

**但这里有一个非常现实的 Xcode IDE 体验风险**：Xcode 编辑器左侧栏那个可以“点一下就跑”的测试菱形 `◆`，对**源码里明文写的 `@Test`** 支持最稳；而对**藏在自定义宏展开里的 `@Test`**，不同版本的 Xcode 经常出现侧边栏菱形消失、或必须展开宏 / 去左侧 Test Navigator 才能点的问题。

所以我的建议是：
* 先在你当前用的 Xcode 版本上做个 5 分钟最小原型实测：如果宏生成的 `@Test` 能稳定给出顺手的一键菱形，就放进 `@Attempt`；
* **一旦发现侧边栏菱形哪怕有一点不稳定，立刻退回明文写 4 行 `@Test(arguments: P0001.allCases)`**。绝不为了省 4 行自动生成的模板代码，牺牲每天高频按几十次的一键测试手感。

### 2. 不要用宏替代普通函数能做好的事
比如构建普通链表 `[1, 2, 3]`、无序数组断言 `expectUnorderedEqual`、浮点数误差比较——普通泛型函数和 `ExpressibleByArrayLiteral` 已经足够清晰、编译快、报错直观，就不要做成宏。宏只留给**需要看 AST、需要代码生成、或需要编译期校验**的场景。

### 3. 留意 `swift-syntax` 对「平时只看到题」和「编译速度」的轻微侵入
这也是唯一需要你在意的小代价：
* 只要刷题 Target 引入了宏（哪怕宏源码放在 `Tooling/` 下），Xcode 就必须加载这个宏包，而宏包依赖 `swift-syntax`：
  1. **视觉层面**：在 `Solve.xcworkspace` 左侧导航栏最底部的 `Package Dependencies` 区域会多出 `LeetCodeKit` / `swift-syntax`（虽然可以长期折叠，但不像纯无依赖工程那样完全“零第三方感”）。
  2. **编译层面**：平时有 DerivedData 缓存基本无感，但每次升级 Xcode 或 Clean Build Folder 时，重编宏插件会多花几十秒（如果配合 Swift 6 的 `swift-syntax` 预编译产物，这个耗时可以压到几秒内）。
* 既然你本来就维护过自己的 Swift 宏库，这个代价对你来说完全可控，只是值得在架构设计阶段先摆在明面上。

---

## 三、加入宏之后，我理想中“最舒服的刷题文件”长这样

如果实测 Xcode 侧边栏菱形稳妥（或者保守保留 4 行明文 `@Test`），你以后每天打开 Xcode 看到的就会是这样一份极其干净的文件：

```swift
import LeetCodeKit
import Testing

@Attempt(P0001.self, note: "一次遍历哈希")
fileprivate class Solution {
    func twoSum(_ nums: [Int], _ target: Int) -> [Int] {
        var seen: [Int: Int] = [:]
        for (i, num) in nums.enumerated() {
            #trace(i, num, seen) // 本地跑测试有清晰日志，提交时自动剥离
            if let j = seen[target - num] { return [j, i] }
            seen[num] = i
        }
        return []
    }
}

// 若实测宏展开菱形不够稳，就只保留下面这 4 行明文（模板自动生成，写完直接点菱形 ◆）
@Suite("0001 两数之和 · 20261217")
private struct Tests {
    @Test(arguments: P0001.allCases)
    func run(_ c: P0001.Case) { P0001.verify(Solution.self, case: c) }
}
```

写完点一下 `◆`（或 `⌘U`）看所有样例逐条变绿，满意后按 `⌘R` 自动抽离纯 `Solution`（同时剥掉 `#trace`）主动提交看反馈。没有命名空间嵌套、没有魔法注释、没有样板胶水、也不怕重名和剧透。

你觉得这种「宏只用在刀刃上（`@Attempt` + `#trace` + `@DesignProblem` + 用例字面量），大框架保持克制」的平衡点，符合你心里的预期吗？还有没有哪个环节是你特别想再深聊的？
