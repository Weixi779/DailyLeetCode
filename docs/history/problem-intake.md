# 从力扣链接到本地题目

历史设计与实验记录。当前实现见[架构](../architecture.md)。

指定题目时先按题号或链接中的 slug 查本地记录。已有题返回路径，重做只读本地模板。首次获取、明确刷新和每日一题查询才访问平台。这个流程独立于题解的编译结果。

## LeetCodeAPI

[LeetCodeClient](../../Packages/LeetCode/Sources/LeetCodeAPI/LeetCodeClient.swift) 属于根 Package 的独立 Target。调用方只处理 [Problem、Example 和 DailyProblem](../../Packages/LeetCode/Sources/LeetCodeAPI/Problem.swift)。请求固定发往力扣中国站，客户端使用临时会话，不读取浏览器、归档工程或环境文件里的凭据。

```swift
import LeetCodeAPI

let client = LeetCodeClient()
let tree = try await client.fetchProblem(id: "104")
let merge = try await client.fetchProblem(slug: "merge-sorted-array")
let today = try await client.fetchDailyProblem()
```

也可以传入题目 URL 调用 `fetchProblem(from:)`。只取链接里的 slug，忽略描述页后缀与计划参数。按数字题号查询时先从按展示题号排序的目录定位候选，核对题号后才请求详情。目录位置不匹配时回退到关键词搜索，非数字展示题号直接搜索。只接受前 50 个候选中唯一完全匹配的结果，详情中的题号和 slug 还须与候选一致。查不到时可直接用链接。

### 对外模型

```swift
public struct Problem: Sendable {
    public let id: String
    public let slug: String
    public let title: String
    public let difficulty: Difficulty
    public let content: String
    public let examples: [Example]
    public let swiftTemplate: String?
    public let outputParameterIndex: Int?
}

public struct Example: Sendable {
    public let inputs: [String]
    public let expectedOutput: String?
}

public enum Difficulty: String, Sendable {
    case easy, medium, hard
}
```

| 对外属性 | Target 内部转换 |
| --- | --- |
| `id`、`slug` | 使用展示题号 `questionFrontendId` 和 `titleSlug`。排序数组返回 "912"，内部 ID "948" 不外露。按 slug 匹配本地题目 |
| `title`、`content` | 标题、题面分别优先中文，缺失时回退英文。题面转换为 Markdown，保留图片链接、示例与约束 |
| `difficulty` | 将平台难度映射为枚举 |
| `examples` | 每组输入对应一个 Example。参数按顺序保留平台文本，预期输出从题面提取，无法配对时为 nil |
| `swiftTemplate` | 仅选取 `codeSnippets` 中 `langSlug == "swift"` 的原始代码，含节点注释。缺失时仍可阅读题面 |
| `outputParameterIndex` | 解码 `metaData.output.paramindex`，从 0 开始。88 为 0，104 为 nil。nil 只表示平台未指定输出参数，不能据此推断所有 void 方法的行为 |

平台响应类型（如 `GraphQL.Question`）、HTML 解析、语言选择和凭证处理留在 LeetCodeAPI 内部。公开题默认匿名读取，受限时明确报告，凭证不写入题库和日志。中国站的 104、88、912 已匿名取到上述数据，未验证全站覆盖。

**Swift 签名以官方模板为准。** 104 的元数据写作 `TreeNode`，模板实际是 `TreeNode?`。88 的模板标明 `inout`，另由平台指定输出位置。生成工具用 SwiftSyntax 读取模板，API 无需依赖 SwiftSyntax，也不再维护一套函数与参数类型模型。

### 新旧题号核对

按页面题号或链接查找，先核对本地题面记录的来源 slug。查找范围仅限新题库，归档不参与去重或轮次计算。首次获取时由 API 返回展示题号和 slug，生成器据此检查目标路径。无法确认身份或目标路径已被另一题占用时，报告冲突，保留原文件。

2026-12-18 在独立副本实测，旧脚手架把 `running-sum-of-1d-array`（1480）注册为 `LT1603`。页面上的 1603 是 `design-parking-system`。同一批输入中，1480 和它的链接应合并，1603 必须单独处理。旧文件保留原名，内部编号不进入新题库。

### 公开示例如何配对

只采集公开示例，不请求隐藏用例。首次取题或手动刷新时，按题面示例块读取输入和输出，兼容 `pre` 和 `example-block`。按参数顺序解析输入，保留字符串内容和数组顺序，与 `exampleTestcaseList` 中的整组参数匹配。不能仅按列表下标拼接，也不能用待测解法的结果填充预期值。

例如 104 的 `[3,9,20,null,null,15,7]` 对应 `3`，`[1,null,2]` 对应 `2`。即使接口把两组输入倒序返回，配对也应保持不变。缺失或有歧义时保留原文并标明待核对，其他已配对的示例仍可生成断言。

**Phase 2 实测。** 2026-12-18 用本阶段 Swift 客户端匿名请求中国站，1、15、20、88、104、146、206、452、912、1480、1603 及当日 3500 共 12 道题均取到 Swift 模板，31 组公开示例都匹配到输出。88 读到输出参数 0，1480 与 1603 返回不同的题号和 slug。实测只覆盖取题与示例配对，尚未生成或执行这些题的 Swift 断言。

[题面解析](../../Packages/LeetCode/Sources/LeetCodeAPI/Statement.swift) 使用 macOS Foundation 的 HTML 整理和节点查询能力。Markdown 和 [示例匹配](../../Packages/LeetCode/Sources/LeetCodeAPI/StatementExample.swift) 分别读取原始节点。无法确认的输出保留在题面中，调用方检查 `expectedOutput` 是否为空。

**离线回归。** `swift test --filter LeetCodeAPITests` 使用精简的固定响应， 覆盖 912 的两种 ID、1 的三组双参数输入、104 的 Swift 签名和中文输出、缺模板、缺翻译、无权限和网络错误。不要把临时接口故障变成本地算法失败。

## LeetCodeGenerator

沿用 [ProblemScaffoldGenerator](../../.archive/DailyLeetCode/Sources/DailyLeetCodeCore/Scaffolding/ProblemScaffoldGenerator.swift) 负责组织写入、[ProblemTemplateRenderer](../../.archive/DailyLeetCode/Sources/DailyLeetCodeCore/Scaffolding/ProblemTemplateRenderer.swift) 负责生成源码的分工。新路径不再写 `ProblemCatalog`。工具使用 [LeetCode 的调用约定](leetcode-kit.md) 输出文本，不需要导入题解 Target。

| 用户动作 | 读取 | 允许写入 |
| --- | --- | --- |
| 首次打开 | 网络题目数据 | 初始化题面与模板、题目 Suite、验证文件 |
| 再次打开 | 已有题面和解法 | 不改文件，不自动展示历史答案 |
| 从空白重做 | 本地 Swift 模板、已有轮次 | 新建独立文件和嵌套 Suite，保留官方函数名与所有旧解 |
| 手动刷新 | 平台最新题面与本地模板 | 仅更新 `Problem.md` 内的官方题面、来源与模板 |
| 新增一种解法 | 当前 Suite | 作者直接添加带 `@Solution` 的函数即可 |

**文件所有权。** 生成器只新建 Swift 文件。验证与所有轮次的解法从生成起归作者维护。刷新不改写任何 Swift 文件或笔记，不自动合并签名或样例变化。需要调整时由作者处理或明确委托 AI。

**重刷命名。** 首刷直接写在题目类型里。下一轮编号从 2 开始，按已有最大轮次递增，不补零。文件名与类型名对应，如 `LT0104+Round2.swift` 中声明 `extension LT0104` 和嵌套的 `@Suite struct Round2`。不重命名首刷，不重写共享验证。若路径或类型名冲突，停止写入并报告。详见[重刷与多解](../architecture.md#重刷与多解)。

**处理未完成与失败。** 先准备完整内容再写入。首次生成遇到文件冲突或中断，不覆盖已有源码。缺少 Swift 签名时仍能看题，说明还缺什么。生成时列出未配对或无法转换为 Swift 的示例。没有可执行断言时，不能生成空测试显示通过。首刷、批量生成和重刷的函数体统一只写 `unimplemented()`。由 [解法宏](leetcode-kit.md#未作答占位)决定是否跳过，生成器不写启用开关或默认返回值。

### 公开示例的生成边界

按[默认不透露解法](../architecture.md#默认不透露解法)生成文件。保留平台明示的输入类型和待实现接口。不要从题意、标签或题解推导辅助类型、存储属性、方法、文件名或注释。设计题保留官方类骨架，避免强行套用单函数模板。

输入能按官方签名直接构造，且可以从返回值或平台明确指定的参数读取结果时，自动生成基本断言。例如 206 可以从值数组构造普通链表，比较返回链表的值序列。141 的 `pos` 仅描述环的位置，160 要求两个链表共享节点。不能可靠构造时保留原始示例，报告缺少的测试，避免生成多余参数或用错误的输入运行。

备题到此即可。用户可以自行补写 `verify` 或原生测试，明确提出需要时 AI 再协助。特殊用例不会自动触发 AI 补写或生成专项判题器。

**样例属于题目。** 首次拉题时把能转换的公开示例写入本题的 `verify`，默认生成 `#expect(actual == expected)`。88 读取调用后的数组。1 和 15 即使允许不同顺序，也直接展示比较差异。146 这类设计题保留操作序列，可按需手写测试。工具不推导特殊判题规则。

## CLI

`LeetCodeGenerator` 是唯一写题库的工具。从仓库根目录执行下列命令。SwiftPM 产品名为 `leetcode`，可执行 Target 为 `LeetCodeCLI`。使用独立二进制时可用 `leetcode --root <目标目录> fetch 104` 指定题库所在的工程目录。

```shell
swift run leetcode fetch 104 88 206
swift run leetcode fetch https://leetcode.cn/problems/3sum/
swift run leetcode fetch --file interview-2027.json
swift run leetcode daily
swift run leetcode retry 104
swift run leetcode refresh 104
swift run leetcode list
```

`--file` 接受 JSON 字符串数组，例如 `["104", "88", "https://leetcode.cn/problems/two-sum/"]`。首版目录名支持正整数展示题号，其他编号报告错误。读取现有题时通过 `Problem.md` 首行的题号和来源链接确认身份，重刷从末尾的 Swift 代码块提取模板。不要手动删除这些标记。若共享验证的参数类型与新模板不兼容，先由作者或 AI 调整验证，再执行重刷。

[模板解析](../../Packages/LeetCode/Sources/LeetCodeGenerator/Template.swift) 只读取声明。首版支持常见整数、布尔、浮点、字符串、字符及数组，以及普通 `TreeNode?` 和 `ListNode?`。缺失模板或类型不支持时只保存题面。能生成接口但没有可靠断言时，草稿保留 `unimplemented()`，不加 `@Solution` 和空 Suite。此时可手写测试。刷新仅更新题面，不补写已有题目的 Swift 文件。

批量输入先核对题目身份，再按题去重。混合备题时，调用方用 `fetch` 创建新题或复用已有题，仅对明确要求重刷的已有题调用一次 `retry`。由生成器确定轮次和文件名。逐题报告新建、复用、新增轮次或失败，返回本地路径和可重试的错误。批量输入文件和人读的 Markdown 计划各自独立，生成器无需解析计划或推断学习进度。

### 每日一题

`LeetCodeAPI` 查询中国站 `todayRecord`，返回包含平台日期和对应 `Problem` 的 `DailyProblem`。使用上海时区核对当天日期，记录缺失或不匹配时报告错误，不随意取第一条。不得用预置题目伪装成功。

- 当天第一次命中新题，走首次生成。若是以前练过的题，复用本地题面与共享验证，按同一命名规则新增空白 Round 文件。
- 以平台日期和题目身份关联当天草稿。同日再次运行返回已有路径，避免覆盖编辑内容或重复追加。希望当天再写一次时显式用 `retry`。
- 仅在成功写入后将草稿文件名保存在 `Problems/.daily/yyyy-MM-dd`。文件冲突或记录指向缺失文件时说明原因，不覆盖已有内容。

### Phase 3 验收

2026-12-18，独立目录中实测 104、88、1 的六个 Swift 文件与手写版逐字节一致。Markdown 保留官方内容，排版有所不同。206 转换链表并比较返回的值序列。146 只生成类接口，141 和 160 的示例需要特殊引用关系，均未生成断言。每日题 3500 分别验证了首刷、已有题追加轮次和同日复用。104 旧解故意失败时，单跑 Round2 通过，整题暴露首刷错误。验证均未改动正式题库。

## Xcode

使用随包提供的 SwiftPM Command Plugin。右键 Package 根节点选择命令，保留默认输入并点 Run。手动从导航器打开文件即可。Xcode 的 Run 和权限弹窗是实际操作的一部分。

| 入口 | 用户输入 | 生成器动作 |
| --- | --- | --- |
| `DailyProblem` | 无需展开 Arguments | `daily` |
| `OpenProblem` | Arguments 传题号或链接 | `fetch` |
| `RetryProblem` | Arguments 明确传本地题号 | `retry`，离线执行 |

插件用 `ArgumentExtractor` 消化 Xcode 附加的 `--target`，不猜当前编辑的文件。104 实验中，插件及其子进程均未读到受控剪贴板文本。显式参数可以传入完整链接。Behavior 无需作为默认安装步骤。

取题需要包目录写入和网络权限。104 实验中本机 HTTPS 经代理转发，仅声明 443 会失败。当前声明 443 和 7897，允许连接任意主机的这两个端口。使用其他端口的代理时，可直接运行 CLI 或调整清单中的 `readLeetCode`。离线重刷只需包目录写入权限。自动分屏、光标定位和在线提交均不影响生成成功。

### 2026-12-18 Xcode 实验

在 Xcode 27.2 打开正式 Package 的隔离副本，预先移走 104。右键根节点，保留默认选中项，逐次批准写入和联网。生成后从项目导航器手动打开文件。

- `DailyProblem` 保持 Arguments 折叠，点 Run 拉到 [3500 · 将数组分割为子数组的最小代价](https://leetcode.cn/problems/minimum-cost-to-divide-array-into-subarrays/description/)。生成题面、草稿和两条公开示例断言。
- `OpenProblem` 展开 Arguments，点 `+`，选中新行后再点复选框右侧输入 `104`，点 Run。新生成的 Swift 草稿和示例文件与手写版逐字一致。
- `RetryProblem` 同样传 `104`，只请求写入权限。新增 `LT0104+Round2.swift`，复用题面和示例。
- 在 My Mac 上点击 Suite 菱形，三份测试报告分别记录 Round2 一项、3500 一项、104 父 Suite 两项。空白实现全部跳过，尚未执行示例断言。

**工具名**

SwiftPM 插件按 Target 名查找工具。为保留短命令 `swift run leetcode`，同一可执行 Target 提供 `LeetCodeCLI` 和 `leetcode` 两个产品。前者与 Target 同名，供插件查找。两个产品都从 [main.swift](../../Packages/LeetCode/Sources/LeetCodeCLI/main.swift) 调用同一份生成逻辑。生成器测试直接依赖 `LeetCodeGenerator` 模块，避免导入有两个产品的可执行 Target 时出现依赖扫描警告。
