//
//  RetryProblem.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation
import PackagePlugin

@main
struct RetryProblem: CommandPlugin {
    func performCommand(context: PluginContext, arguments: [String]) async throws {
        var extractor = ArgumentExtractor(arguments)
        _ = extractor.extractOption(named: "target")
        let inputs = extractor.remainingArguments
        guard inputs.count == 1, Int(inputs[0]) != nil else {
            Diagnostics.error("请在 Arguments 中填写一个本地题号")
            return
        }

        let tool = try context.tool(named: "LeetCodeCLI")
        let process = Process()
        process.executableURL = tool.url
        process.arguments = ["--root", context.package.directoryURL.path, "retry"] + inputs
        try process.run()
        process.waitUntilExit()
        if process.terminationStatus != 0 {
            Diagnostics.error("离线新增空白轮次失败，请查看命令输出")
        }
    }
}
