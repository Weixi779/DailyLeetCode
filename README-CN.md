# LeetCode

[English](README.md) · [架构设计](docs/architecture.md)

用 Xcode 打开根目录的 [Package.swift](Package.swift)，或在仓库根目录运行 `swift build`。需要 Swift 6.2 或更高版本，最低部署版本为 macOS 14。

目前只有可构建的 `LeetCode` 库骨架，尚无外部依赖、题目或测试。下一步用 104 验证 Swift Testing 和 `@Solution`。拉题命令和 Xcode 插件仍在设计中。

> 新版 Swift Testing 工作流中，如果某道题没写完导致其他题也无法编译，在 Xcode 里选中整个未完成的函数（含 `@Solution`），按 `⌘ /` 临时注释，回来时再按一次即可恢复。

## 历史工程

[旧工作区](Archive/README-CN.md) 和历史题解保存在 `Archive/`，不参与根 Package 的构建和轮次计算。归档说明保留原文，其中的仓库根目录现在是 `Archive/`。查看旧题请运行 `cd Archive`，再运行 `scripts/dl.sh list --all`。其他命令以 `scripts/dl.sh` 为准。
