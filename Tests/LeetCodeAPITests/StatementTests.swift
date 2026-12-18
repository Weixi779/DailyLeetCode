//
//  StatementTests.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Testing
@testable import LeetCodeAPI

@Test func twoSumIgnoresProseAndPreservesGroups() throws {
    let statement = try Statement(html: """
    <p>每种输入只会对应一个答案。</p>
    <pre><strong>输入：</strong>nums = [2, 7,11,15], target = 9
    <strong>输出：</strong>[0,1]
    解释：nums[0] + nums[1] == 9</pre>
    <pre>输入：nums = [3,2,4], target = 6
    输出：[1,2]</pre>
    <pre>输入：nums = [3,3], target = 6
    输出：[0,1]</pre>
    """)
    let examples = statement.examples(for: ["[2,7,11,15]\n9", "[3,2,4]\n6", "[3,3]\n6"])
    #expect(examples.map(\.inputs) == [["[2,7,11,15]", "9"], ["[3,2,4]", "6"], ["[3,3]", "6"]])
    #expect(examples.map(\.expectedOutput) == ["[0,1]", "[1,2]", "[0,1]"])
}

@Test func blockWithStringsAndMissingOrAmbiguousResults() throws {
    let statement = try Statement(html: #"""
    <div class="example-block"><p><strong>输入：</strong> s = "x, y", a = [[1, 2]]</p><p>输出： "a b"</p></div>
    <pre>输入：s = "xy"
    输出：true</pre>
    <pre>输入：s = "xy"
    输出：false</pre>
    <pre>输入：s = ""
    输出：待定</pre>
    """#)
    let result = statement.examples(for: ["\"x, y\"\n[[1,2]]", "\"x,y\"\n[[1,2]]", "\"xy\"", "\"\""])
    #expect(result.map(\.expectedOutput) == ["\"a b\"", nil, nil, nil])
}

@Test func designOperationSequence() throws {
    let statement = try Statement(html: """
    <pre><strong>输入</strong>
    ["LRUCache", "get"]
    [[2], [1]]
    <strong>输出</strong>
    [null, -1]</pre>
    """)
    let result = statement.examples(for: ["[\"LRUCache\",\"get\"]\n[[2],[1]]"])
    #expect(result.first?.expectedOutput == "[null, -1]")
}

@Test func nestedExamplePreservesImagesWithoutCountingTwice() throws {
    let statement = try Statement(html: """
    <div class="example-block"><pre><img src="tree.jpg">Input: x = 1
    Output: 2</pre></div>
    """)
    #expect(statement.examples(for: ["1"]).first?.expectedOutput == "2")
    #expect(statement.markdown.contains("![](tree.jpg)"))
}

@Test func invalidTokensCannotCollapseIntoValidNumbers() throws {
    let statement = try Statement(html: """
    <pre>Input: x = 1 2
    Output: 3</pre>
    <pre>Input: x = 45
    Output: 6</pre>
    """)
    let examples = statement.examples(for: ["12", "4 5", "45"])
    #expect(examples.map(\.expectedOutput) == [nil, nil, "6"])
}

@Test func siblingSamplesStayIndependent() throws {
    let statement = try Statement(html: """
    <div class="example-block">
    <pre>Input: a = 1
    Output: 2</pre>
    <pre>Input: a = 1
    Output: 3</pre>
    <pre>Input: a = 2
    Output: 4</pre>
    </div>
    """)
    #expect(statement.examples(for: ["1", "2"]).map(\.expectedOutput) == [nil, "4"])
}
