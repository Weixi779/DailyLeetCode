//
//  DailyProblem.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation
import PackagePlugin

@main
struct DailyProblem: CommandPlugin {
    func performCommand(context: PluginContext, arguments: [String]) async throws {
        var extractor = ArgumentExtractor(arguments)
        _ = extractor.extractOption(named: "target")
        let inputs = extractor.remainingArguments
        guard inputs.isEmpty else {
            Diagnostics.error("每日一题无需参数")
            return
        }

        let tool = try context.tool(named: "LeetCodeCLI")
        let process = Process()
        process.executableURL = tool.url
        process.arguments = ["--root", context.package.directoryURL.path, "daily"] + inputs
        try process.run()
        process.waitUntilExit()
        if process.terminationStatus != 0 {
            Diagnostics.error("获取中国站每日一题失败，请查看命令输出")
        }
    }
}
