//
//  GeneratorTests.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation
import Testing
@testable import LeetCodeAPI
@testable import LeetCodeGenerator

private let tree = "class Solution { func maxDepth(_ root: TreeNode?) -> Int {} }"

private func problem(_ template: String? = tree, title: String = "二叉树的最大深度") -> Problem {
    Problem(id: "104", slug: "maximum-depth-of-binary-tree", title: title, difficulty: .easy,
            content: "题面", examples: [Example(inputs: ["[1,null,2]"], expectedOutput: "2")],
            swiftTemplate: template, outputParameterIndex: nil)
}

private func withProblems(_ body: (URL) throws -> Void) throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    try body(directory)
}

@Test func reuseRefreshAndOfflineRoundsPreserveWork() throws {
    try withProblems { root in
        let first = try ProblemGenerator.generate(problem(), in: root)
        let local = try #require(try LocalProblem.find(id: "104", in: root))
        let shared = local.directory.appendingPathComponent("LT0104+Examples.swift")
        let initial = try String(contentsOf: first.file, encoding: .utf8)
        #expect(initial.contains("@Solution\n    func maxDepth(_ root: TreeNode?) -> Int"))
        #expect(try String(contentsOf: shared, encoding: .utf8).contains("Examples.tree([1, nil, 2])"))
        let answer = initial.replacing("unimplemented()", with: "return 42")
        try answer.write(to: first.file, atomically: true, encoding: .utf8)
        let examples = try String(contentsOf: shared, encoding: .utf8) + "// personal case\n"
        try examples.write(to: shared, atomically: true, encoding: .utf8)
        #expect(try ProblemGenerator.generate(problem(), in: root).action == "REUSED")
        _ = try ProblemGenerator.refresh(local, with: problem(title: "新标题"))
        let updated = try #require(try LocalProblem.find(id: "104", in: root))
        #expect(updated.statement.contains("新标题"))
        let second = try ProblemGenerator.retry(updated)
        #expect(second.file.lastPathComponent == "LT0104+Round2.swift")
        let source = try String(contentsOf: second.file, encoding: .utf8)
        for file in [first.file, shared, second.file] {
            let text = try String(contentsOf: file, encoding: .utf8)
            #expect(text.hasPrefix("//\n//  \(file.lastPathComponent)\n//  LeetCode\n//\n//  Created by weixi on "))
        }
        #expect(source.contains("extension LT0104"))
        #expect(source.contains("@Suite\n    struct Round2"))
        #expect(source.contains("unimplemented()"))
        #expect(!source.contains("42"))
        #expect(try ProblemGenerator.retry(updated).file.lastPathComponent == "LT0104+Round3.swift")
        #expect(try String(contentsOf: first.file, encoding: .utf8) == answer)
        #expect(try String(contentsOf: shared, encoding: .utf8) == examples)
    }
}

@Test func repeatedGenerationPreservesRoundsWithoutDailyRecords() throws {
    try withProblems { root in
        let first = try ProblemGenerator.generate(problem(), in: root)
        let local = try #require(try LocalProblem.find(id: "0104", in: root))
        let round = try ProblemGenerator.retry(local)
        let repeated = try ProblemGenerator.generate(problem(), in: root)
        #expect(repeated.action == "REUSED")
        #expect(repeated.file == first.file)
        #expect(repeated.description.contains("第 104 题已存在"))
        #expect(repeated.description.contains("RetryProblem"))
        #expect(try FileManager.default.contentsOfDirectory(atPath: root.path) == ["LT0104"])
        let files = try FileManager.default.contentsOfDirectory(atPath: local.directory.path)
        #expect(files.filter { $0.contains("+Round") } == [round.file.lastPathComponent])
        try FileManager.default.removeItem(at: first.file)
        #expect(throws: GeneratorError.self) { try ProblemGenerator.generate(problem(), in: root) }
    }
}

@Test func typeConflictAndChangedSignatureBlockRetry() throws {
    try withProblems { root in
        let first = try ProblemGenerator.generate(problem(), in: root)
        let local = try #require(try LocalProblem.find(id: "104", in: root))
        try "struct LT0104 { struct Round2 {} }".write(to: first.file, atomically: true, encoding: .utf8)
        #expect(throws: GeneratorError.self) { try ProblemGenerator.retry(local) }
        try "struct LT0104 {}".write(to: first.file, atomically: true, encoding: .utf8)
        _ = try ProblemGenerator.refresh(local, with: problem("class Solution { func maxDepth(_ x: Int) -> Int {} }"))
        let updated = try #require(try LocalProblem.find(id: "104", in: root))
        #expect(throws: GeneratorError.self) { try ProblemGenerator.retry(updated) }
    }
}

@Test func unsupportedTemplateIsReadableWithoutAPassingTest() throws {
    try withProblems { root in
        let result = try ProblemGenerator.generate(problem(nil), in: root)
        #expect(result.file.lastPathComponent == "Problem.md")
        #expect(try String(contentsOf: result.file, encoding: .utf8).contains("题面"))
        let local = try #require(try LocalProblem.find(id: "104", in: root))
        #expect(throws: GeneratorError.self) { try ProblemGenerator.retry(local) }
    }
}

@Test func designClassHasOnlyItsInterface() throws {
    let template = try #require(Template("""
    class LRUCache {
        init(_ capacity: Int) {}
        func get(_ key: Int) -> Int { return 99 }
        func put(_ key: Int, _ value: Int) {}
    }
    """))
    let source = template.draft(name: "LT0146", verified: false)
    #expect(source.contains("class LRUCache"))
    #expect(source.contains("init(_ capacity: Int)"))
    #expect(!source.contains("99"))
    #expect(!source.contains("@Solution"))
    #expect(!source.contains("@Suite"))
    #expect(!source.contains("var "))
}

@Test func inoutUsesOnlyExplicitMetadata() throws {
    let template = Template("class Solution { func merge(_ nums: inout [Int], _ n: Int) {} }")
    let method = try #require(template?.solution)
    let cases = [Example(inputs: ["[]", "0"], expectedOutput: "[]")]
    let valid = ExamplesRenderer(name: "LT0088", method: method, examples: cases, outputIndex: 0)
    let source = try #require(valid.source)
    #expect(source.contains("var first: [Int] = []"))
    #expect(source.contains("solve(&first, 0)"))
    #expect(source.contains("#expect(first == []"))
    let missing = ExamplesRenderer(name: "LT0088", method: method, examples: cases, outputIndex: nil)
    #expect(missing.source == nil)
}

@Test func listValuesAndUnpairedCases() throws {
    let template = Template("class Solution { func reverseList(_ head: ListNode?) -> ListNode? {} }")
    let method = try #require(template?.solution)
    let cases = [
        Example(inputs: ["[1,2]"], expectedOutput: "[2,1]"),
        Example(inputs: ["[]"], expectedOutput: nil),
        Example(inputs: ["[1,2]", "0"], expectedOutput: "[2,1]"),
        Example(inputs: ["[true]"], expectedOutput: "[1]")
    ]
    let rendered = ExamplesRenderer(name: "LT0206", method: method, examples: cases, outputIndex: nil)
    #expect(rendered.skipped == [2, 3, 4])
    #expect(rendered.source?.contains("Examples.values(solve(first)) == [2, 1]") == true)
}

@Test func incompleteNeighborDoesNotBlockURLLookup() throws {
    try withProblems { root in
        _ = try ProblemGenerator.generate(problem(), in: root)
        let broken = root.appendingPathComponent("LT0999")
        try FileManager.default.createDirectory(at: broken, withIntermediateDirectories: false)
        #expect(try LocalProblem.find(slug: "maximum-depth-of-binary-tree", in: root)?.id == "104")
        #expect(throws: (any Error).self) { try LocalProblem.find(id: "999", in: root) }
    }
}

@Test func reuseWithoutTemplateKeepsStatementOnly() throws {
    try withProblems { root in
        let first = try ProblemGenerator.generate(problem(nil), in: root)
        let repeated = try ProblemGenerator.generate(problem(nil), in: root)
        #expect(repeated.file == first.file)
        #expect(repeated.note.contains("仅有题面"))
    }
}

@Test func roundNamesInsideStringsDoNotReserveTypes() throws {
    try withProblems { root in
        let first = try ProblemGenerator.generate(problem(), in: root)
        let local = try #require(try LocalProblem.find(id: "104", in: root))
        let source = #"struct LT0104 { let note = "Round2" }; struct Other { struct Round2 {} }"#
        try source.write(to: first.file, atomically: true, encoding: .utf8)
        #expect(try ProblemGenerator.retry(local).file.lastPathComponent == "LT0104+Round2.swift")
    }
}

@Test func listReportsBrokenDirectoriesAndKeepsValidProblems() throws {
    try withProblems { root in
        _ = try ProblemGenerator.generate(problem(), in: root)
        try FileManager.default.createDirectory(at: root.appendingPathComponent("LT0123"),
                                                 withIntermediateDirectories: false)
        var skipped = [String]()
        let items = try LocalProblem.list(in: root) { name, _ in skipped.append(name) }
        #expect(skipped == ["LT0123"])
        #expect(items.map(\.id) == ["104"])
    }
}

@Test func duplicateInputsAreRemovedBeforeLookup() {
    let link = "https://leetcode.cn/problems/two-sum/description/?from=test"
    let inputs = ["LT0123", "123", "0123", "123", link, "https://leetcode.com/problems/two-sum/", "88", "LT0123"]
    #expect(Command.uniqueInputs(inputs) == ["LT0123", "123", link, "88"])
}

@Test func reuseReportsMissingExamples() throws {
    try withProblems { root in
        let design = problem("class Cache { init(_ size: Int) {} }")
        _ = try ProblemGenerator.generate(design, in: root)
        let reused = try ProblemGenerator.generate(design, in: root)
        #expect(reused.note.contains("没有共享示例"))
        #expect(reused.note.contains("已存在"))
    }
}

@Test func simultaneousFetchesPublishOneDraft() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: root) }
    let actions = try await withThrowingTaskGroup(of: String.self) { group in
        for _ in 0..<8 {
            group.addTask { try ProblemGenerator.generate(problem(), in: root).action }
        }
        var actions = [String]()
        for try await action in group { actions.append(action) }
        return actions.sorted()
    }
    #expect(actions == ["CREATED"] + Array(repeating: "REUSED", count: 7))
    #expect(try FileManager.default.contentsOfDirectory(atPath: root.path) == ["LT0104"])
}
