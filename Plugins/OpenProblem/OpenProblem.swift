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
        var extractor = ArgumentExtractor(arguments)
        _ = extractor.extractOption(named: "target")
        let inputs = extractor.remainingArguments
        guard inputs.count == 1, !inputs[0].hasPrefix("-") else {
            Diagnostics.error("请在 Arguments 中填写一个题号或链接")
            return
        }

        let tool = try context.tool(named: "LeetCodeCLI")
        let process = Process()
        process.executableURL = tool.url
        process.arguments = ["--root", context.package.directoryURL.path, "fetch"] + inputs
        try process.run()
        process.waitUntilExit()
        if process.terminationStatus != 0 {
            Diagnostics.error("按题号或链接准备题目失败，请查看命令输出")
        }
    }
}
