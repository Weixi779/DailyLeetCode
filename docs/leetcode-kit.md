# LeetCode · 从一行 @Solution 开始

[返回架构](architecture.md) · 根 Package 的库产品 `LeetCode` 和宏 Target `LeetCodeMacros`。

## 写题的人需要知道什么

```swift
@Solution
func maxDepth(_ root: TreeNode?) -> Int
```

在题目类型或它的扩展中给一个普通方法加上 `@Solution`，这就是一份可验证的解法。递归、辅助函数、成员状态都由作者控制。普通方法调用只执行原函数体。同一轮内用不同函数名区分解法。跨轮次可以保留相同的官方函数名。

题目类型负责提供与该题匹配的 `static func verify`。以 104 为例，工具根据两组公开示例生成以下验证代码。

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

建议首版只暴露这个宏声明。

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
        LT0104.verify { LT0104().maxDepth($0) }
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
LT0104.verify { LT0104.Round2().maxDepth($0) }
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

参考归档中的 TreeNode 和 [ListNode](../Archive/DailyLeetCode/Sources/DailyLeetCodeCore/Definition/ListNode.swift)。沿用 LeetCode Swift 模板的类名、可变属性、可选引用和初始化方法。保留 `TreeNode.val/left/right` 与 `ListNode.val/next`。层序数组与树、值数组与链表之间的转换留在测试侧，解法直接接收平台签名里的节点类型。算法训练本身需要手写的遍历、反转、搜索等逻辑留给解法。若将来采用参数化测试，可传入不可变的值数组，在验证时新建可变节点。

## 原型边界和下一步

| 验证过什么 | 证据和限制 |
| --- | --- |
| Xcode 27.2 编辑器 | 带显式题目参数的 `@Solution(LT0104.self)` 在同一文件内通过 Suite 菱形一起运行。Test Navigator 单独运行 DFS、BFS 的两份结果各只有一个测试。函数旁没有各自的源码菱形 |
| 2026-12-18 临时 Swift 包 | 无参 `@Solution` 分别挂在 `struct LT0104` 的 DFS 和另一文件的 `extension LT0104` 的 BFS。按 LT0104 筛选得到两项测试。BFS 每层加二时，DFS 通过，BFS 的 6 和 4 分别未匹配 3 和 2。尚未在该变体上复测编辑器点击 |
| 双属性对照 | `@Test(arguments:)` 会丢弃算法返回值。曾出现错误答案在算法入口显示通过。改写函数体能检测错误，但改变普通调用行为并引入警告。放弃这条路线 |

下一轮先验证下面三件事，暂不向外增加配置参数。

1. **调用形状。** 覆盖可默认构造的题目结构体及其扩展里的嵌套轮次。拿两数之和、合并有序数组补测多参数、参数标签与 `inout` 透传。遇到不支持的签名，指出具体限制并允许直接写 `@Test`。
2. **身份和状态。** 同一题两个不同函数名，另一题重复用 `dfs`。单独运行不串题。给实例加计数器，确认第二个样例从初始值开始。重复函数名不能悄悄漏测。
3. **编辑体验。** 从新建文件直接进入 Xcode，确认索引完成后能点菱形。验证新生成的 Round 文件在索引后可以直接点子 Suite 菱形，并记录断言失败时的跳转位置。此前整文件替换曾导致标记暂时消失，原因未确定。
