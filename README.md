# LeetCode

[中文](README-CN.md) · [Architecture (中文)](docs/architecture.md)

Open [LeetCode.xcodeproj](LeetCode.xcodeproj) in Xcode. Select the `Practice` scheme and My Mac. Tested with Xcode 27.2, Swift 6.4.2 and SwiftSyntax 604.0.0. The deployment target is macOS 14.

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

- **DailyProblem** — Click Run for today’s problem on leetcode.cn. Existing problems are reported as `REUSED`. Choose RetryProblem for a fresh round.
- **OpenProblem** — Expand Arguments, click `+`, enter a number such as `104` or a link in the new row, then click Run.
- **RetryProblem** — Enter a local problem number the same way to create a blank round offline, such as `LT0104+Round2.swift`.

Allow project writes when prompted. The first two commands also request network access on ports 443 and 7897. Open the generated files under `Problems/` manually.

### Command line

Run from the repository root. Fetch reuses existing problems. Retry creates a blank round offline. Refresh updates only the statement and template.

Use `./scripts/leetcode` for shell scripts. If invoking a SwiftPM plugin directly from the repository root, add `--allow-writing-to-directory "$PWD/Problems"` before the plugin verb because the practice files live outside the package.

```sh
./scripts/leetcode daily
./scripts/leetcode fetch 104 88 206
./scripts/leetcode fetch --file problems.json
./scripts/leetcode retry 104
./scripts/leetcode refresh 104
./scripts/leetcode list
```

Use a JSON string array such as `["104", "88", "https://leetcode.cn/problems/two-sum/"]`. Each problem is prepared once. Check the output for skipped directories and missing examples. `REUSED` only confirms an existing file. Design problems and unsupported examples need manual tests.

## Tests

From the repository root, run just 104 or omit `-only-testing` for all practice problems. The second command tests the infrastructure separately.

```sh
xcodebuild test -project LeetCode.xcodeproj -scheme Practice -destination 'platform=macOS' -only-testing:Practice/LT0104
swift test --package-path Packages/LeetCode
```

[AI guidelines](AGENTS.md) · [Previous workspace](.archive/README.md)
