//
//  ProblemGenerator.swift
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

struct Outcome {
    let action: String
    let file: URL
    var note: String = ""

    var description: String {
        "\(action) \(file.path)" + (note.isEmpty ? "" : " · " + note)
    }
}

enum ProblemGenerator {
    private static func markdown(_ problem: Problem) -> String {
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

    static func generate(_ problem: Problem, in root: URL) throws -> Outcome {
        let files = FileManager.default
        func reuseExisting() throws -> Outcome? {
            guard let existing = try LocalProblem.find(id: problem.id, in: root) else { return nil }
            guard existing.slug == problem.slug else { throw GeneratorError("同一题号对应了不同来源") }
            return try existing.reuse()
        }
        if let existing = try reuseExisting() { return existing }
        let name = try LocalProblem.name(for: problem.id)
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
        do {
            try files.moveItem(at: staging, to: directory)
        } catch {
            // Another fetch may have published this problem while we rendered it.
            if let existing = try reuseExisting() { return existing }
            throw error
        }
        let path = contents[name + ".swift"] == nil ? "Problem.md" : name + ".swift"
        return Outcome(action: "CREATED", file: directory.appendingPathComponent(path), note: note)
    }

    static func refresh(_ local: LocalProblem, with problem: Problem) throws -> Outcome {
        guard local.id == problem.id, local.slug == problem.slug else { throw GeneratorError("刷新时题目身份不匹配") }
        let url = local.directory.appendingPathComponent("Problem.md")
        try markdown(problem).write(to: url, atomically: true, encoding: .utf8)
        return Outcome(action: "REFRESHED", file: url, note: "仅更新题面和模板，Swift 文件保持不变")
    }

    static func retry(_ local: LocalProblem) throws -> Outcome {
        let files = FileManager.default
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
}
