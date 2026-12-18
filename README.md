# LeetCode

[中文](README-CN.md) · [Architecture (中文)](docs/architecture.md)

Open [Package.swift](Package.swift) in Xcode. Select the `LeetCode-Package` scheme and My Mac. Tested with Xcode 27.2, Swift 6.4.2 and SwiftSyntax 604.0.0. The deployment target is macOS 14.

## Practice

| Statement | Editor |
| --- | --- |
| [104 · Maximum Depth of Binary Tree](Problems/LT0104/Problem.md) | [LT0104.swift](Problems/LT0104/LT0104.swift) |
| [88 · Merge Sorted Array](Problems/LT0088/Problem.md) | [LT0088.swift](Problems/LT0088/LT0088.swift) |
| [1 · Two Sum](Problems/LT0001/Problem.md) | [LT0001.swift](Problems/LT0001/LT0001.swift) |

Replace `unimplemented()` with your code and click the diamond beside `@Suite`. A method containing only the placeholder is skipped automatically. Ordinary function calls never run tests.

Use a different method name for a second `@Solution` in the same round. The parent suite runs all rounds. A nested suite runs only its round. Use Test Navigator to run a single solution. Add cases in the adjacent `+Examples.swift` file. Local examples compare results directly, including array order. LeetCode makes the final assessment.

> If an unfinished solution blocks compilation, select the whole function including `@Solution` and press `⌘ /` to comment it out. Press it again to resume.

## Fetch and practice again

Right-click **LeetCode** in Xcode’s Project navigator. Keep the default selection.

- **DailyProblem** — Click Run for today’s problem on leetcode.cn. Running it again that day reuses the same files.
- **OpenProblem** — Expand Arguments, click `+`, enter a number such as `104` or a link in the new row, then click Run.
- **RetryProblem** — Enter a local problem number the same way to create a blank round offline, such as `LT0104+Round2.swift`.

Allow package writes when prompted. The first two commands also request network access on ports 443 and 7897. Open the generated files under `Problems/` manually.

### Command line

Run from the repository root. Fetch reuses existing problems. Retry creates a blank round offline. Refresh updates only the statement and template.

```sh
swift run leetcode daily
swift run leetcode fetch 104 88 206
swift run leetcode retry 104
swift run leetcode refresh 104
swift run leetcode list
```

## Maintenance

Run `swift test --filter LT0104` for problem 104, `swift test --filter LeetCodeTests` for library and macro tests, or `swift test` for all tests. All three practice problems start out skipped. The [LeetCodeAPI target](Sources/LeetCodeAPI/LeetCodeClient.swift) fetches public problems from leetcode.cn by number, slug or URL and reads the daily problem by Shanghai date. Run `swift test --filter LeetCodeAPITests` for offline checks. Use `swift test --filter LeetCodeGeneratorTests` to check generation. Design problems and unsupported examples need manual tests.

The [previous workspace](Archive/README.md) and past solutions live in `Archive/`. They are excluded from the root package and practice history. Run `scripts/dl.sh list --all` from `Archive/` to list the old problems.
