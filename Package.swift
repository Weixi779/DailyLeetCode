// swift-tools-version: 6.2

import CompilerPluginSupport
import Foundation
import PackageDescription

// Keep statements next to solutions without bundling them as test resources.
let problems = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Problems")
let documents = try FileManager.default.subpathsOfDirectory(atPath: problems.path)
    .filter { $0.hasSuffix(".md") }
    .sorted()

let package = Package(
    name: "LeetCode",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "LeetCode", targets: ["LeetCode"]),
        .executable(name: "leetcode", targets: ["LeetCodeGenerator"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", exact: "604.0.0")
    ],
    targets: [
        .target(name: "LeetCode", dependencies: ["LeetCodeMacros"]),
        .target(name: "LeetCodeAPI"),
        .executableTarget(
            name: "LeetCodeGenerator",
            dependencies: [
                "LeetCodeAPI",
                .product(name: "SwiftParser", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax")
            ]
        ),
        .testTarget(name: "LeetCodeGeneratorTests", dependencies: ["LeetCodeGenerator", "LeetCodeAPI"]),
        .testTarget(name: "LeetCodeAPITests", dependencies: ["LeetCodeAPI"]),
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
