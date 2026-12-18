# LeetCode · 从一行 @Solution 开始

历史设计与实验记录。当前实现见[架构](../architecture.md)。

## 写题的人需要知道什么

```swift
@Solution
func maxDepth(_ root: TreeNode?) -> Int
```

在题目类型或它的扩展中给一个普通方法加上 `@Solution`，这就是一份可验证的解法。递归、辅助函数、成员状态都由作者控制。普通方法调用只执行原函数体。同一轮内用不同函数名区分解法。跨轮次可以保留相同的官方函数名。

题目类型负责提供与该题匹配的 `static func verify`。以 104 为例，[共享验证文件](../../Problems/LT0104/LT0104+Examples.swift)使用两组公开示例。下方用构造器展示等价输入。

```swift
import LeetCode
import Testing

extension LT0104 {
    static func verify(_ solve: (TreeNode?) -> Int) {
        let root = TreeNode(3, TreeNode(9), TreeNode(20, TreeNode(15), TreeNode(7)))
        #expect(solve(root) == 3, "示例 1 · [3,9,20,nil,nil,15,7]")
        #expect(solve(TreeNode(1, nil, TreeNode(2))) == 2, "示例 2 · [1,nil,2]")
    }
}
```

想补空树时，在这里加一行 `#expect(solve(nil) == 0, "空树")`，所有解法都会跑到它。

本地只做基本比较。104 比较整数，88 比较调用后的数组，15 直接比较嵌套数组。顺序不同就展示差异，最终由 LeetCode 判题。宏和库都不实现特殊判题规则。

## 宏生成测试入口

[库入口](../../Packages/LeetCode/Sources/LeetCode/LeetCode.swift)只暴露一个解法宏。

```swift
@attached(peer, names: suffixed(Examples))
public macro Solution() = #externalMacro(
    module: "LeetCodeMacros",
    type: "SolutionMacro"
)
```

`PeerMacro` 从词法上下文读取外层类型，从函数声明读取方法名。已作答的 `maxDepth` 在同一作用域生成以下同级类型。使用端的测试文件需要导入 `Testing`。

```swift
struct maxDepthExamples {
    @Test
    func check() {
        LT0104.verify {
            let solution = LT0104()
            return solution.maxDepth($0)
        }
    }
}
```

为什么保留这几行细节？

- **实例的生命周期。** 每次 `solve(input)` 都构造一个新实例。直接传 `LT0104().maxDepth` 会让多组输入共用同一个实例，引用状态有机会从上个样例泄漏。每组树和链表也要重新构造。
- **测试的身份。** `maxDepthExamples` 和 `bfsExamples` 分开显示，分别归入所在轮次的 Suite。不要为每个实现重复声明同名顶层 `private struct Tests`。
- **验证的粒度。** 一份解法对应一个测试，里面可以有多条断言。整题失败后，先定位解法，再看哪条输入出错。当前原型报告指向共享断言。是否需要透传 `SourceLocation`，要观察 Xcode 跳转体验。
- **递归的边界。** 只有生成的测试入口调用 `verify`。函数内部的递归和外部普通调用都不会进入判题流程。

### 跨文件嵌套 Suite

宏从词法上下文分别确定题目类型和解法实例类型。首刷两者都是 `LT0104`。在 `extension LT0104` 中的 `@Suite struct Round2` 里，宏在 `Round2` 内生成同级测试类型，调用如下。

```swift
LT0104.verify {
    let solution = LT0104.Round2()
    return solution.maxDepth($0)
}
```

各轮的 `maxDepthExamples` 位于各自作用域。每个样例创建当前轮次的新实例，所有轮次共用题目级的 `verify`。父 Suite 自动收集子 Suite，无需手工登记。

2026-12-18 在 Xcode 27.2 用真实宏原型和三个独立文件实测。实验类型名为 `Retry02`、`Retry03`，下表使用最终命名。四份 xcresult 的执行名单如下。

| 点击入口 | 条件 | 实际结果 |
| --- | --- | --- |
| 第二轮菱形 | 首刷返回 0 | 只运行第二轮，1 通过 |
| 父 Suite 菱形 | 首刷返回 0 | 共 3 项，首刷失败，第二、三轮通过 |
| 父 Suite 菱形 | 修复首刷 | 3 通过 |
| 第二轮菱形 | 再次单独执行 | 只运行第二轮，1 通过 |

### 未作答占位

库提供 `public func unimplemented() -> Never`。普通调用会终止执行。占位只用于尚未实现的函数，不要在算法分支中保留它。

宏按语法检查函数体，忽略注释与空白。仅当唯一语句是无参数调用 `unimplemented()` 时，将生成的 `check()` 标记为 `@Test(.disabled("未作答"))`。不禁用父 Suite，不改写算法函数，也不按返回值或 TODO 注释推测完成度。其他函数体生成普通 `@Test`。跳过不豁免编译错误。

2026-12-18 在 Xcode 27.2 用独立的 104 宏原型点击同一个 Suite 菱形。占位时 1 项跳过，改为 `return 0` 后 1 项失败，恢复占位后再次跳过，换成正确递归后 1 项通过。再加一份未作答实现，报告为 1 项通过、1 项跳过。全过程无需手动启用测试。

## 库与宏的分工

| Target | 使用者 | 责任 |
| --- | --- | --- |
| `LeetCode` | 题目测试文件 | 宏声明、`unimplemented()`、节点定义和测试需要的节点与数组转换 |
| `LeetCodeMacros` | Swift 编译器 | 生成同级测试代码，给无法支持的声明提供诊断 |
| 测试 Target | 维护者 | 比较宏展开，并用真实调用文件验证编译、测试发现和失败归属 |

## 节点与测试辅助能力

共享库首版只内置平台通用的 `TreeNode` 和 `ListNode`。题目特有的 `Node` 仅按官方提供的定义放入题目作用域，避免同名冲突。不同轮次共享该定义。平台要求选手自己设计的结构留给练习者，即使只有一个空声明也不预置。

解法应能沿用平台给出的接口。不要为了本地方便给节点加上平台没有的协议遵循、字面量初始化或算法方法。测试侧负责把公开示例转换成输入，再把可直接观察的输出转成便于断言的值。遇到需要特殊引用关系的示例，按[生成边界](problem-intake.md#公开示例的生成边界)处理。

参考归档中的 TreeNode 和 [ListNode](../../.archive/DailyLeetCode/Sources/DailyLeetCodeCore/Definition/ListNode.swift)。沿用 LeetCode Swift 模板的类名、可变属性、可选引用和初始化方法。保留 `TreeNode.val/left/right` 与 `ListNode.val/next`。层序数组与树、值数组与链表之间的转换留在测试侧，解法直接接收平台签名里的节点类型。算法训练本身需要手写的遍历、反转、搜索等逻辑留给解法。若将来采用参数化测试，可传入不可变的值数组，在验证时新建可变节点。

## 原型边界和下一步

| 验证过什么 | 证据和限制 |
| --- | --- |
| Xcode 27.2 编辑器 | 带显式题目参数的 `@Solution(LT0104.self)` 在同一文件内通过 Suite 菱形一起运行。Test Navigator 单独运行 DFS、BFS 的两份结果各只有一个测试。函数旁没有各自的源码菱形 |
| 2026-12-18 临时 Swift 包 | 无参 `@Solution` 分别挂在 `struct LT0104` 的 DFS 和另一文件的 `extension LT0104` 的 BFS。按 LT0104 筛选得到两项测试。BFS 每层加二时，DFS 通过，BFS 的 6 和 4 分别未匹配 3 和 2。尚未在该变体上复测编辑器点击 |
| 双属性对照 | `@Test(arguments:)` 会丢弃算法返回值。曾出现错误答案在算法入口显示通过。改写函数体能检测错误，但改变普通调用行为并引入警告。放弃这条路线 |

## Phase 1 验收

2026-12-18，Xcode 27.2、Swift 6.4.2、SwiftSyntax 604.0.0。正式题库保留三个空白函数，真实实现和故障注入仅在独立副本中验证。

- **104。** 实际点击第二轮、父 Suite、占位的第二轮、恢复实现的第二轮。四份 xcresult 分别记录 1 项通过、3 项通过、1 项跳过、1 项通过。让首刷返回 0 时，单跑第二轮仍通过，父 Suite 报首刷两组示例失败，定位到共享验证文件。再增加一个不同名的方法，四份解法可同时运行。同轮同名重载会因生成的测试类型重名而编译失败。嵌套轮次使用 `struct`。直接在嵌套 `class` 中声明解法会收到宏诊断，避免误跑外层同名方法。
- **88 和 1。** 正确实现通过全部六组公开示例。把 88 改为空操作时两组失败，把 1 改为返回空数组时三组失败。
- **库回归。** [实例与参数测试](../../Packages/LeetCode/Tests/LeetCodeTests/SolutionTests.swift)覆盖普通调用、可变成员、跨轮同名、同轮多解、参数标签和 `inout`。[节点测试](../../Packages/LeetCode/Tests/LeetCodeTests/NodesTests.swift)覆盖稀疏树与链表转换。节点助手只用于普通无环输入。
- **编辑器。** 导航器中可同时看到 `Problem.md` 和解法。测试入口在 `@Suite` 左侧，单个方法可从 Test Navigator 运行。插件生成新文件后的索引体验留到插件接入时验证。
