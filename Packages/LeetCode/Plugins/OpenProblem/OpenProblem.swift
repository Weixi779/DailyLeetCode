//
//  OpenProblem.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation
import PackagePlugin

@main
struct OpenProblem: CommandPlugin {
    func performCommand(context: PluginContext, arguments: [String]) async throws {
        let root = context.package.directoryURL.deletingLastPathComponent().deletingLastPathComponent()
        guard FileManager.default.fileExists(atPath: root.appendingPathComponent("LeetCode.xcodeproj").path) else {
            Diagnostics.error("找不到 LeetCode.xcodeproj，请从工程根节点运行插件")
            return
        }
        try run(root: root, tool: context.tool(named: "LeetCodeCLI").url, arguments: arguments)
    }

    private func run(root: URL, tool: URL, arguments: [String]) throws {
        var extractor = ArgumentExtractor(arguments)
        _ = extractor.extractOption(named: "target")
        let inputs = extractor.remainingArguments
        guard inputs.count == 1, !inputs[0].hasPrefix("-") else {
            Diagnostics.error("请在 Arguments 中填写一个题号或链接")
            return
        }

        let process = Process()
        process.executableURL = tool
        process.arguments = ["--root", root.path, "fetch"] + inputs
        try process.run()
        process.waitUntilExit()
        if process.terminationStatus != 0 {
            Diagnostics.error("按题号或链接准备题目失败，请查看命令输出")
        }
    }
}

#if canImport(XcodeProjectPlugin)
import XcodeProjectPlugin

extension OpenProblem: XcodeCommandPlugin {
    func performCommand(context: XcodePluginContext, arguments: [String]) throws {
        try run(root: context.xcodeProject.directoryURL, tool: context.tool(named: "LeetCodeCLI").url, arguments: arguments)
    }
}
#endif
