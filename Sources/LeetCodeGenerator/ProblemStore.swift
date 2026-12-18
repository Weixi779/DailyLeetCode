//
//  ProblemStore.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation
import LeetCodeAPI
import SwiftParser
import SwiftSyntax

struct GeneratorError: LocalizedError {
    let errorDescription: String?
    init(_ message: String) { errorDescription = message }
}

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
              try ProblemStore.name(for: String(header.1)) == directory.lastPathComponent else {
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
}

struct Outcome {
    let action: String
    let file: URL
    var note: String = ""

    var description: String {
        "\(action) \(file.path)" + (note.isEmpty ? "" : " · " + note)
    }
}

struct ProblemStore {
    let root: URL
    private let files = FileManager.default

    init(root: URL) throws {
        self.root = root
        guard !root.isSymbolicLink else { throw GeneratorError("题库目录不能是符号链接") }
        try files.createDirectory(at: root, withIntermediateDirectories: true)
    }

    static func name(for id: String) throws -> String {
        guard id.wholeMatch(of: /[0-9]+/) != nil, let n = Int32(id), n > 0 else {
            throw GeneratorError("仅支持正整数展示题号：\(id)")
        }
        return String(format: "LT%04d", n)
    }

    func local(id: String) throws -> LocalProblem? {
        let directory = root.appendingPathComponent(try Self.name(for: id))
        guard files.fileExists(atPath: directory.path) else { return nil }
        return try LocalProblem(directory: directory)
    }

    private func directories() throws -> [URL] {
        try files.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.wholeMatch(of: /LT[0-9]+/) != nil }
    }

    func local(slug: String) throws -> LocalProblem? {
        // An incomplete, unrelated draft must not prevent an offline URL hit.
        let matches = try directories().compactMap { try? LocalProblem(directory: $0) }
            .filter { $0.slug == slug }
        guard matches.count <= 1 else { throw GeneratorError("多个本地题号对应同一来源") }
        return matches.first
    }

    func list(onInvalid: (String, Error) -> Void) throws -> [LocalProblem] {
        try directories().compactMap { directory -> LocalProblem? in
            do {
                return try LocalProblem(directory: directory)
            } catch {
                onInvalid(directory.lastPathComponent, error)
                return nil
            }
        }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    private func reusedDraft(_ file: URL, for local: LocalProblem) -> Outcome {
        let examples = local.directory.appendingPathComponent(local.name + "+Examples.swift")
        let note = files.fileExists(atPath: examples.path) ? "" : "没有共享示例文件，请手动确认测试"
        return Outcome(action: "REUSED", file: file, note: note)
    }

    func reuse(_ local: LocalProblem) throws -> Outcome {
        if files.fileExists(atPath: local.draft.path) {
            return reusedDraft(local.draft, for: local)
        }
        guard local.template == nil else { throw GeneratorError("\(local.name) 缺少首刷文件，已保留现状") }
        return Outcome(action: "REUSED", file: local.directory.appendingPathComponent("Problem.md"), note: "仅有题面")
    }

    private func markdown(_ problem: Problem) -> String {
        var text = "# [\(problem.id) · \(problem.title)](https://leetcode.cn/problems/\(problem.slug)/)\n\n\(problem.content)\n"
        if let template = problem.swiftTemplate {
            text += "\n## Swift\n\n```swift\n" + template.trimmingCharacters(in: .newlines) + "\n```\n"
        }
        return text.replacing(/[ \t]+(?=\r?\n)/, with: "")
    }

    private static func swiftFile(_ filename: String, body: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy/MM/dd"
        return """
        //
        //  \(filename)
        //  LeetCode
        //
        //  Created by weixi on \(formatter.string(from: Date())).
        //

        \(body)
        """
    }

    func create(_ problem: Problem) throws -> Outcome {
        if let existing = try local(id: problem.id) {
            guard existing.slug == problem.slug else { throw GeneratorError("同一题号对应了不同来源") }
            return try reuse(existing)
        }
        let name = try Self.name(for: problem.id)
        let directory = root.appendingPathComponent(name)
        var contents = ["Problem.md": markdown(problem)]
        var note = ""
        if let template = Template(problem.swiftTemplate) {
            var verified = false
            if let method = template.solution {
                let examples = ExamplesRenderer(name: name, method: method, examples: problem.examples,
                                                outputIndex: problem.outputParameterIndex)
                if let source = examples.source {
                    let filename = name + "+Examples.swift"
                    contents[filename] = Self.swiftFile(filename, body: source)
                    verified = true
                }
                if !examples.skipped.isEmpty { note = "未生成断言的示例：\(examples.skipped)" }
                if problem.examples.isEmpty { note = "没有公开输入，未生成断言" }
            } else {
                note = "设计题，操作序列保留在题面，未生成断言"
            }
            let filename = name + ".swift"
            contents[filename] = Self.swiftFile(filename, body: template.draft(name: name, verified: verified))
        } else {
            note = "Swift 模板缺失或暂不支持，仅保存题面"
        }

        // Publish all files together. Never merge into an existing problem directory.
        let staging = root.appendingPathComponent("." + UUID().uuidString)
        try files.createDirectory(at: staging, withIntermediateDirectories: false)
        defer { try? files.removeItem(at: staging) }
        for (filename, source) in contents {
            try source.write(to: staging.appendingPathComponent(filename), atomically: true, encoding: .utf8)
        }
        try files.moveItem(at: staging, to: directory)
        let path = contents[name + ".swift"] == nil ? "Problem.md" : name + ".swift"
        return Outcome(action: "CREATED", file: directory.appendingPathComponent(path), note: note)
    }

    func refresh(_ local: LocalProblem, with problem: Problem) throws -> Outcome {
        guard local.id == problem.id, local.slug == problem.slug else { throw GeneratorError("刷新时题目身份不匹配") }
        let url = local.directory.appendingPathComponent("Problem.md")
        try markdown(problem).write(to: url, atomically: true, encoding: .utf8)
        return Outcome(action: "REFRESHED", file: url, note: "仅更新题面和模板，Swift 文件保持不变")
    }

    func retry(_ local: LocalProblem) throws -> Outcome {
        guard let template = local.template, files.fileExists(atPath: local.draft.path) else {
            throw GeneratorError("\(local.name) 缺少首刷文件或可用的本地 Swift 模板")
        }
        let paths = try files.contentsOfDirectory(at: local.directory, includingPropertiesForKeys: nil)
        let rounds = paths.compactMap { url -> Int? in
            let filename = url.lastPathComponent
            guard let match = filename.wholeMatch(of: /(LT[0-9]+)\+Round([0-9]+)\.swift/),
                  match.1 == local.name else { return nil }
            return Int(match.2)
        }
        let last = rounds.max() ?? 1
        guard last < Int.max else { throw GeneratorError("轮次超出范围") }
        let round = last + 1
        let type = "Round\(round)"
        let file = local.directory.appendingPathComponent(local.name + "+" + type + ".swift")
        let examples = local.name + "+Examples.swift"
        var verified = false
        for path in paths where path.pathExtension == "swift" {
            let source = try String(contentsOf: path, encoding: .utf8)
            let members = Self.members(of: local.name, in: Parser.parse(source: source))
            guard !members.contains(where: { $0.asProtocol(NamedDeclSyntax.self)?.name.text == type }) else {
                throw GeneratorError("\(type) 名称冲突，未写入")
            }
            if path.lastPathComponent == examples, let method = template.solution {
                guard Self.hasVerifier(in: members, method: method) else {
                    throw GeneratorError("共享验证与模板签名不匹配，请先核对 \(examples)")
                }
                verified = true
            }
        }
        let draft = template.draft(name: local.name, round: round, verified: verified)
        let text = Self.swiftFile(file.lastPathComponent, body: draft)
        try Data(text.utf8).write(to: file, options: .withoutOverwriting)
        return Outcome(action: "RETRY", file: file, note: verified ? "" : "未绑定自动验证")
    }

    private static func members(of name: String, in syntax: SourceFileSyntax) -> [DeclSyntax] {
        syntax.statements.flatMap { statement -> [DeclSyntax] in
            if let type = statement.item.as(StructDeclSyntax.self), type.name.text == name {
                return type.memberBlock.members.map(\.decl)
            }
            if let ext = statement.item.as(ExtensionDeclSyntax.self), ext.extendedType.trimmedDescription == name {
                return ext.memberBlock.members.map(\.decl)
            }
            return []
        }
    }

    private static func hasVerifier(in members: [DeclSyntax], method: Template.Method) -> Bool {
        let signature = method.signature.filter { !$0.isWhitespace }
        return members.contains { member in
            guard let function = member.as(FunctionDeclSyntax.self),
                  function.name.text == "verify",
                  function.modifiers.contains(where: { $0.name.text == "static" }),
                  function.signature.parameterClause.parameters.count == 1,
                  let parameter = function.signature.parameterClause.parameters.first,
                  parameter.firstName.text == "_" else { return false }
            return parameter.type.tokens(viewMode: .sourceAccurate).map(\.text).joined() == signature
        }
    }

    func daily(_ daily: DailyProblem) throws -> Outcome {
        let directory = root.appendingPathComponent(".daily")
        guard !directory.isSymbolicLink, daily.date.wholeMatch(of: /[0-9]{4}-[0-9]{2}-[0-9]{2}/) != nil else {
            throw GeneratorError("每日记录路径无效")
        }
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        // Serialize daily invocations across the CLI and editor without a persistent lock file.
        let lock = open(directory.path, O_RDONLY)
        guard lock >= 0 else { throw GeneratorError("无法打开每日记录目录") }
        defer { close(lock) }
        guard flock(lock, LOCK_EX) == 0 else { throw GeneratorError("无法锁定每日记录目录") }
        let record = directory.appendingPathComponent(daily.date)
        guard !record.isSymbolicLink else { throw GeneratorError("每日记录不能是符号链接") }
        let problem = daily.problem
        let local = try local(id: problem.id)
        if let local, local.slug != problem.slug { throw GeneratorError("每日题号与本地来源冲突") }
        if files.fileExists(atPath: record.path) {
            let filename = try String(contentsOf: record, encoding: .utf8)
            guard let local,
                  let match = filename.wholeMatch(of: /(LT[0-9]+)(?:\+Round[0-9]+)?\.swift/),
                  match.1 == local.name
            else { throw GeneratorError("每日记录与本地题目不匹配") }
            let file = local.directory.appendingPathComponent(filename)
            guard files.fileExists(atPath: file.path) else { throw GeneratorError("当日草稿已缺失：\(filename)") }
            return reusedDraft(file, for: local)
        }
        if let local, local.template == nil { return try reuse(local) }
        let outcome = try local.map(retry) ?? create(problem)
        if outcome.file.pathExtension == "swift" {
            try Data(outcome.file.lastPathComponent.utf8).write(to: record, options: .withoutOverwriting)
        }
        return outcome
    }
}

private extension URL {
    var isSymbolicLink: Bool {
        (try? resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) == true
    }
}
