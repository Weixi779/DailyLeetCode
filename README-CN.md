# LeetCode

[English](README.md) · [架构设计](docs/architecture.md)

用 Xcode 打开根目录的 [Package.swift](Package.swift)，选择 `LeetCode-Package` 和 My Mac。当前验证环境为 Xcode 27.2、Swift 6.4.2 和 SwiftSyntax 604.0.0，最低部署版本为 macOS 14。

## 开始写题

| 题面 | 打开解法 |
| --- | --- |
| [104 · 二叉树的最大深度](Problems/LT0104/Problem.md) | [LT0104.swift](Problems/LT0104/LT0104.swift) |
| [88 · 合并两个有序数组](Problems/LT0088/Problem.md) | [LT0088.swift](Problems/LT0088/LT0088.swift) |
| [1 · 两数之和](Problems/LT0001/Problem.md) | [LT0001.swift](Problems/LT0001/LT0001.swift) |

把 `unimplemented()` 替换成自己的实现，点 `@Suite` 左边的菱形。只保留占位调用时显示跳过，无需手动启用。普通函数调用不会触发测试。

同一轮可再写一个不同名的 `@Solution`。父 Suite 跑整题，嵌套 Round 的菱形只跑该轮。可在 Test Navigator 中单独运行某个解法。公开示例放在同目录的 `+Examples.swift`，可自行添加反例。结果默认直接比较，包括数组顺序，最终以力扣判题为准。

> 如果没写完的代码导致其他题无法编译，选中整个未完成的函数（含 `@Solution`），按 `⌘ /` 临时注释，回来时再按一次即可恢复。

## 拉题与重刷

在 Xcode 项目导航器右键根节点 **LeetCode**，保留默认选中项。

- **DailyProblem** 直接点 Run，取中国站每日一题。同一天重复执行会复用当天的文件。
- **OpenProblem** 展开 Arguments，点 `+`，在新行填题号或链接，如 `104`，点 Run。
- **RetryProblem** 同样填本地题号，离线生成空白的下一轮，如 `LT0104+Round2.swift`。

按提示允许写入，前两个命令还需要联网。从 `Problems/` 手动打开新文件即可。[权限和代理说明](docs/problem-intake.md#xcode)

### 命令行

在仓库根目录运行。普通拉题复用已有文件，重刷离线新增一个空白 Round，刷新只更新题面和模板。

```sh
swift run leetcode daily
swift run leetcode fetch 104 88 206
swift run leetcode retry 104
swift run leetcode refresh 104
swift run leetcode list
```

## 维护

`swift test --filter LT0104` 只跑 104，`swift test --filter LeetCodeTests` 验证库与宏，`swift test` 做完整回归。三题初始均为未作答。[LeetCodeAPI](docs/problem-intake.md#leetcodeapi) 已支持按展示题号、slug 和链接匿名取题，以及查询中国站每日一题。用 `swift test --filter LeetCodeAPITests` 离线验证。用 `swift test --filter LeetCodeGeneratorTests` 验证[生成器](docs/problem-intake.md#cli)。设计题和无法转换的示例需自行补测试。

[旧工作区](Archive/README-CN.md) 和历史题解保存在 `Archive/`，不参与根 Package 构建和轮次计算。查看旧题可在 `Archive/` 下运行 `scripts/dl.sh list --all`。
