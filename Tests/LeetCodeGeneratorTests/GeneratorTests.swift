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

private func withStore(_ body: (ProblemStore) throws -> Void) throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let store = try ProblemStore(root: directory)
    defer { try? FileManager.default.removeItem(at: directory) }
    try body(store)
}

@Test func reuseRefreshAndOfflineRoundsPreserveWork() throws {
    try withStore { store in
        let first = try store.create(problem())
        let local = try #require(try store.local(id: "104"))
        let shared = local.directory.appendingPathComponent("LT0104+Examples.swift")
        let initial = try String(contentsOf: first.file, encoding: .utf8)
        #expect(initial.contains("@Solution\n    func maxDepth(_ root: TreeNode?) -> Int"))
        #expect(try String(contentsOf: shared, encoding: .utf8).contains("Examples.tree([1, nil, 2])"))
        let answer = initial.replacing("unimplemented()", with: "return 42")
        try answer.write(to: first.file, atomically: true, encoding: .utf8)
        let examples = try String(contentsOf: shared, encoding: .utf8) + "// personal case\n"
        try examples.write(to: shared, atomically: true, encoding: .utf8)
        #expect(try store.create(problem()).action == "REUSED")
        _ = try store.refresh(local, with: problem(title: "新标题"))
        let updated = try #require(try store.local(id: "104"))
        #expect(updated.statement.contains("新标题"))
        let second = try store.retry(updated)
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
        #expect(try store.retry(updated).file.lastPathComponent == "LT0104+Round3.swift")
        #expect(try String(contentsOf: first.file, encoding: .utf8) == answer)
        #expect(try String(contentsOf: shared, encoding: .utf8) == examples)
    }
}

@Test func dailyReusesTheSameRoundAndRejectsMissingFiles() throws {
    try withStore { store in
        let first = DailyProblem(date: "2026-12-18", problem: problem())
        let second = DailyProblem(date: "2026-12-19", problem: problem())
        #expect(try store.daily(first).action == "CREATED")
        #expect(try store.daily(first).action == "REUSED")
        let round = try store.daily(second)
        #expect(round.file.lastPathComponent == "LT0104+Round2.swift")
        #expect(try store.daily(second).file == round.file)
        try FileManager.default.removeItem(at: round.file)
        #expect(throws: GeneratorError.self) { try store.daily(second) }
    }
}

@Test func typeConflictAndChangedSignatureBlockRetry() throws {
    try withStore { store in
        let first = try store.create(problem())
        let local = try #require(try store.local(id: "104"))
        try "struct LT0104 { struct Round2 {} }".write(to: first.file, atomically: true, encoding: .utf8)
        #expect(throws: GeneratorError.self) { try store.retry(local) }
        try "struct LT0104 {}".write(to: first.file, atomically: true, encoding: .utf8)
        _ = try store.refresh(local, with: problem("class Solution { func maxDepth(_ x: Int) -> Int {} }"))
        let updated = try #require(try store.local(id: "104"))
        #expect(throws: GeneratorError.self) { try store.retry(updated) }
    }
}

@Test func unsupportedTemplateIsReadableWithoutAPassingTest() throws {
    try withStore { store in
        let result = try store.create(problem(nil))
        #expect(result.file.lastPathComponent == "Problem.md")
        #expect(try String(contentsOf: result.file, encoding: .utf8).contains("题面"))
        let local = try #require(try store.local(id: "104"))
        #expect(throws: GeneratorError.self) { try store.retry(local) }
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
    try withStore { store in
        _ = try store.create(problem())
        let broken = store.root.appendingPathComponent("LT0999")
        try FileManager.default.createDirectory(at: broken, withIntermediateDirectories: false)
        #expect(try store.local(slug: "maximum-depth-of-binary-tree")?.id == "104")
        #expect(throws: (any Error).self) { try store.local(id: "999") }
    }
}

@Test func dailyWithoutTemplateKeepsStatementOnly() throws {
    try withStore { store in
        let day = DailyProblem(date: "2026-12-18", problem: problem(nil))
        let first = try store.daily(day)
        #expect(first.file.lastPathComponent == "Problem.md")
        #expect(try store.daily(day).file == first.file)
        #expect(!FileManager.default.fileExists(atPath: store.root.appendingPathComponent(".daily/2026-12-18").path))
    }
}

@Test func roundNamesInsideStringsDoNotReserveTypes() throws {
    try withStore { store in
        let first = try store.create(problem())
        let local = try #require(try store.local(id: "104"))
        let source = #"struct LT0104 { let note = "Round2" }; struct Other { struct Round2 {} }"#
        try source.write(to: first.file, atomically: true, encoding: .utf8)
        #expect(try store.retry(local).file.lastPathComponent == "LT0104+Round2.swift")
    }
}

@Test func listReportsBrokenDirectoriesAndKeepsValidProblems() throws {
    try withStore { store in
        _ = try store.create(problem())
        try FileManager.default.createDirectory(at: store.root.appendingPathComponent("LT0123"),
                                                 withIntermediateDirectories: false)
        var skipped = [String]()
        let items = try store.list { name, _ in skipped.append(name) }
        #expect(skipped == ["LT0123"])
        #expect(items.map(\.id) == ["104"])
    }
}

@Test func duplicateInputsAreRemovedBeforeLookup() {
    let link = "https://leetcode.cn/problems/two-sum/description/?from=test"
    let inputs = ["LT0123", "123", "0123", "123", link, "https://leetcode.com/problems/two-sum/", "88", "LT0123"]
    #expect(Command.uniqueInputs(inputs) == ["LT0123", "123", link, "88"])
}

@Test func reuseReportsMissingExamplesForFetchAndDaily() throws {
    try withStore { store in
        let daily = DailyProblem(date: "2026-12-18", problem: problem("class Cache { init(_ size: Int) {} }"))
        _ = try store.daily(daily)
        #expect(try store.create(daily.problem).note.contains("没有共享示例"))
        #expect(try store.daily(daily).note.contains("没有共享示例"))
        let round = DailyProblem(date: "2026-12-19", problem: daily.problem)
        _ = try store.daily(round)
        #expect(try store.daily(round).note.contains("没有共享示例"))
    }
}
