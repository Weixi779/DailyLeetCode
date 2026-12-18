// swift-tools-version: 6.2

import CompilerPluginSupport
import Foundation
import PackageDescription

// Keep statements next to solutions without bundling them as test resources.
let problems = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Problems")
let documents = try FileManager.default.subpathsOfDirectory(atPath: problems.path)
    .filter { $0.hasSuffix(".md") }
    .sorted()

let writeProblems = PluginPermission.writeToPackageDirectory(reason: "在 Problems 中创建练习文件")
let readLeetCode = PluginPermission.allowNetworkConnections(
    scope: .all(ports: [443, 7897]),
    reason: "匿名读取力扣中国站公开题目（HTTPS 或本机代理）"
)

let package = Package(
    name: "LeetCode",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "LeetCode", targets: ["LeetCode"]),
        .executable(name: "LeetCodeCLI", targets: ["LeetCodeCLI"]),
        .executable(name: "leetcode", targets: ["LeetCodeCLI"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", exact: "604.0.0")
    ],
    targets: [
        .target(name: "LeetCode", dependencies: ["LeetCodeMacros"]),
        .target(name: "LeetCodeAPI"),
        .executableTarget(name: "LeetCodeCLI", dependencies: ["LeetCodeGenerator"]),
        .target(
            name: "LeetCodeGenerator",
            dependencies: [
                "LeetCodeAPI",
                .product(name: "SwiftParser", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax")
            ]
        ),
        .testTarget(name: "LeetCodeGeneratorTests", dependencies: ["LeetCodeGenerator", "LeetCodeAPI"]),
        .testTarget(name: "LeetCodeAPITests", dependencies: ["LeetCodeAPI"]),
        .plugin(
            name: "DailyProblem",
            capability: .command(
                intent: .custom(verb: "daily-problem", description: "获取中国站每日一题"),
                permissions: [writeProblems, readLeetCode]
            ),
            dependencies: ["LeetCodeCLI"]
        ),
        .plugin(
            name: "OpenProblem",
            capability: .command(
                intent: .custom(verb: "open-problem", description: "按题号或链接准备题目"),
                permissions: [writeProblems, readLeetCode]
            ),
            dependencies: ["LeetCodeCLI"]
        ),
        .plugin(
            name: "RetryProblem",
            capability: .command(
                intent: .custom(verb: "retry-problem", description: "离线新增空白轮次"),
                permissions: [writeProblems]
            ),
            dependencies: ["LeetCodeCLI"]
        ),
        .macro(
            name: "LeetCodeMacros",
            dependencies: [
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax")
            ]
        ),
        .testTarget(name: "LeetCodeTests", dependencies: ["LeetCode"]),
        .testTarget(
            name: "Problems",
            dependencies: ["LeetCode"],
            path: "Problems",
            exclude: documents
        )
    ]
)
