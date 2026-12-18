// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "LeetCode",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "LeetCode", targets: ["LeetCode"])
    ],
    targets: [
        .target(name: "LeetCode")
    ]
)
