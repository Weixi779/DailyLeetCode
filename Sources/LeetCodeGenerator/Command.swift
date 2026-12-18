//
//  Command.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation
import LeetCodeAPI

package enum Command {
    static let usage = """
    leetcode fetch 104 88 1
    leetcode fetch https://leetcode.cn/problems/reverse-linked-list/
    leetcode fetch --file problems.json
    leetcode retry 104
    leetcode refresh 104
    leetcode daily
    leetcode list

    从 Package 根目录运行，或在命令前加 --root <目录>。
    JSON 文件是由展示题号或链接组成的字符串数组。
    """

    package static func run() async {
        do {
            var args = Array(CommandLine.arguments.dropFirst())
            var root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            if args.first == "--root", args.count >= 2 {
                root = URL(fileURLWithPath: args[1])
                args.removeFirst(2)
            } else if !FileManager.default.fileExists(atPath: root.appendingPathComponent("Package.swift").path) {
                throw GeneratorError("请在 Package 根目录运行或指定 --root")
            }
            guard let command = args.first, !["help", "--help", "-h"].contains(command) else {
                print(usage)
                return
            }
            args.removeFirst()
            let store = try ProblemStore(root: root.appendingPathComponent("Problems"))
            let client = LeetCodeClient()
            switch (command, args.count) {
            case ("list", 0):
                for item in try store.list() { print(item.name, item.slug, item.directory.path) }
            case ("daily", 0):
                let daily = try await client.fetchDailyProblem()
                print(daily.date, try store.daily(daily).description)
            case ("retry", 1), ("refresh", 1):
                guard let local = try store.local(id: args[0]) else { throw GeneratorError("请先 fetch 该题") }
                if command == "retry" {
                    print(try store.retry(local).description)
                } else {
                    let question = try await client.fetchProblem(slug: local.slug)
                    print(try store.refresh(local, with: question).description)
                }
            case ("fetch", _):
                if args.first == "--file" {
                    guard args.count == 2 else { throw GeneratorError(usage) }
                    let data = try Data(contentsOf: URL(fileURLWithPath: args[1]))
                    args = try JSONDecoder().decode([String].self, from: data)
                }
                guard !args.isEmpty else { throw GeneratorError(usage) }
                try await fetch(args, store: store, client: client)
            default: throw GeneratorError(usage)
            }
        } catch {
            fail(error.localizedDescription)
            exit(1)
        }
    }

    private static func fetch(_ items: [String], store: ProblemStore, client: LeetCodeClient) async throws {
        var seen = Set<String>()
        var failures = 0
        for item in items {
            do {
                let local: LocalProblem?
                let slug: String?
                if let url = URL(string: item), url.scheme != nil {
                    let source = try LeetCodeClient.slug(from: url)
                    slug = source
                    local = try store.local(slug: source)
                } else {
                    slug = nil
                    local = try store.local(id: item)
                }
                if let local {
                    let outcome = try store.reuse(local)
                    if seen.insert(local.id).inserted { print(outcome.description) }
                    continue
                }
                let problem: Problem
                if let slug {
                    problem = try await client.fetchProblem(slug: slug)
                } else {
                    problem = try await client.fetchProblem(id: item)
                }
                let outcome = try store.create(problem)
                if seen.insert(problem.id).inserted { print(outcome.description) }
            } catch {
                failures += 1
                fail("\(item) · \(error.localizedDescription)")
            }
        }
        if failures > 0 { throw GeneratorError("\(failures) 项失败，请仅重试失败项") }
    }

    private static func fail(_ message: String) {
        FileHandle.standardError.write(Data("ERROR \(message)\n".utf8))
    }
}
