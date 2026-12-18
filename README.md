# LeetCode

[中文](README-CN.md) · [Architecture (中文)](docs/architecture.md)

Open [Package.swift](Package.swift) in Xcode or run `swift build` at the repository root. The package requires Swift 6.2 or later and targets macOS 14 or later.

The `LeetCode` library builds without external dependencies. There are no problems or tests yet. The next step is to try Swift Testing and `@Solution` with problem 104. The CLI and Xcode plugins are planned.

> In the proposed Swift Testing workflow, if an unfinished solution blocks other problems from compiling, select the entire function including `@Solution` in Xcode and press `⌘ /` to comment it out. Press it again to resume.

## Archive

The [previous workspace](Archive/README.md) and past solutions live in `Archive/`. They are excluded from the root package and practice history. The archived README refers to `Archive/` as the repository root. Run `cd Archive`, then `scripts/dl.sh list --all` to list the old problems. See `scripts/dl.sh` for available commands.
