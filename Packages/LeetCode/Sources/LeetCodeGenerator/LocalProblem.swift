//
//  LocalProblem.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation

struct LocalProblem {
    let directory: URL
    let id: String
    let slug: String
    let statement: String

    var name: String { directory.lastPathComponent }
    var draft: URL { directory.appendingPathComponent(name + ".swift") }

    init(directory: URL) throws {
        self.directory = directory
        let file = directory.appendingPathComponent("Problem.md")
        guard !directory.isSymbolicLink, !file.isSymbolicLink else { throw GeneratorError("题目路径是符号链接") }
        statement = try String(contentsOf: file, encoding: .utf8)
        guard let header = statement.firstMatch(of: /^# \[([0-9]+) · .*?\]\(https:\/\/leetcode\.cn\/problems\/([a-zA-Z0-9_-]+)\/\)/),
              try Self.name(for: String(header.1)) == directory.lastPathComponent else {
            throw GeneratorError("无法确认 \(directory.lastPathComponent) 的题号和来源")
        }
        id = String(header.1)
        slug = String(header.2)
    }

    var template: Template? {
        let marker = "\n## Swift\n\n```swift\n"
        guard let start = statement.range(of: marker, options: .backwards)?.upperBound,
              let end = statement[start...].range(of: "\n```")?.lowerBound else { return nil }
        return Template(String(statement[start..<end]))
    }

    static func name(for id: String) throws -> String {
        guard id.wholeMatch(of: /[0-9]+/) != nil, let n = Int32(id), n > 0 else {
            throw GeneratorError("仅支持正整数展示题号：\(id)")
        }
        return String(format: "LT%04d", n)
    }

    static func find(id: String, in root: URL) throws -> LocalProblem? {
        let directory = root.appendingPathComponent(try Self.name(for: id))
        guard FileManager.default.fileExists(atPath: directory.path) else { return nil }
        return try LocalProblem(directory: directory)
    }

    static func find(slug: String, in root: URL) throws -> LocalProblem? {
        // Ignore broken neighbors when looking up a URL offline.
        let matches = try list(in: root).filter { $0.slug == slug }
        guard matches.count <= 1 else { throw GeneratorError("多个本地题号对应同一来源") }
        return matches.first
    }

    static func list(in root: URL, onInvalid: (String, Error) -> Void = { _, _ in }) throws -> [LocalProblem] {
        try FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.wholeMatch(of: /LT[0-9]+/) != nil }
            .compactMap { directory -> LocalProblem? in
                do {
                    return try LocalProblem(directory: directory)
                } catch {
                    onInvalid(directory.lastPathComponent, error)
                    return nil
                }
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    func reuse() throws -> Outcome {
        guard FileManager.default.fileExists(atPath: draft.path) else {
            guard template == nil else { throw GeneratorError("\(name) 缺少首刷文件，已保留现状") }
            return Outcome(action: "REUSED", file: directory.appendingPathComponent("Problem.md"),
                           note: "第 \(id) 题已存在，仅有题面")
        }
        var note = "第 \(id) 题已存在，已复用原文件。重刷请运行 RetryProblem 或 ./scripts/leetcode retry \(id)"
        let examples = directory.appendingPathComponent(name + "+Examples.swift")
        if !FileManager.default.fileExists(atPath: examples.path) {
            note += " · 没有共享示例文件，请手动确认测试"
        }
        return Outcome(action: "REUSED", file: draft, note: note)
    }
}

extension URL {
    var isSymbolicLink: Bool {
        (try? resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) == true
    }
}
