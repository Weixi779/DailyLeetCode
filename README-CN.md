# LeetCode

[English](README.md) · [架构设计](docs/architecture.md)

用 Xcode 打开根目录的 [LeetCode.xcodeproj](LeetCode.xcodeproj)，选择 `Practice` 和 My Mac。当前验证环境为 Xcode 27.2、Swift 6.4.2 和 SwiftSyntax 604.0.0，最低部署版本为 macOS 14。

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

- **DailyProblem** 直接点 Run，取中国站每日一题。已有题会提示“已存在”并复用原文件。想从空白开始时，点 RetryProblem。
- **OpenProblem** 展开 Arguments，点 `+`，在新行填题号或链接，如 `104`，点 Run。
- **RetryProblem** 同样填本地题号，离线生成空白的下一轮，如 `LT0104+Round2.swift`。

按提示允许写入，前两个命令还需要联网。从 `Problems/` 手动打开新文件即可。[权限和代理说明](docs/architecture.md#xcode)

### 命令行

在仓库根目录运行。普通拉题复用已有文件，重刷离线新增一个空白 Round，刷新只更新题面和模板。

```sh
./scripts/leetcode daily
./scripts/leetcode fetch 104 88 206
./scripts/leetcode fetch --file problems.json
./scripts/leetcode retry 104
./scripts/leetcode refresh 104
./scripts/leetcode list
```

题单文件是 JSON 字符串数组，如 `["104", "88", "https://leetcode.cn/problems/two-sum/"]`。同题只准备一次。留意命令输出，`list` 会跳过损坏目录并警告，`REUSED` 只表示文件已存在。设计题或无法可靠比对的示例需自己补测试。

## 测试

从仓库根目录执行。第一条只跑 104，去掉 `-only-testing` 可跑全部练习。第二条单独验证基础设施。

```sh
xcodebuild test -project LeetCode.xcodeproj -scheme Practice -destination 'platform=macOS' -only-testing:Practice/LT0104
swift test --package-path Packages/LeetCode
```

[AI 协作](AGENTS.md) · [旧工程](.archive/README-CN.md)
