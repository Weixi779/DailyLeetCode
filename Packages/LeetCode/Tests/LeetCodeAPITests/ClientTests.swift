//
//  ClientTests.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation
import Testing
@testable import LeetCodeAPI

// Trimmed public responses. Requests never leave the test process.
private func client(status: Int = 200, respond: @escaping @Sendable (String) throws -> String) -> LeetCodeClient {
    LeetCodeClient { request in
        #expect(request.httpMethod == "POST")
        #expect(request.url?.absoluteString == "https://leetcode.cn/graphql/")
        #expect(request.value(forHTTPHeaderField: "Cookie") == nil)
        let body = try #require(request.httpBody)
        let url = try #require(request.url)
        let response = try #require(HTTPURLResponse(
            url: url, statusCode: status, httpVersion: nil, headerFields: nil
        ))
        return (Data(try respond(String(decoding: body, as: UTF8.self)).utf8), response)
    }
}

private let sortArray = #"""
{"data":{"question":{
    "questionId":"948","questionFrontendId":"912","titleSlug":"sort-an-array",
    "title":"Sort an Array","translatedTitle":" ","difficulty":"Medium","isPaidOnly":false,
    "translatedContent":null,"content":"<pre>Input: nums = [5,2,3,1]\nOutput: [1,2,3,5]</pre>",
    "exampleTestcaseList":["[5,2,3,1]"],"codeSnippets":[{"langSlug":"cpp","code":"ignored"}]
}}}
"""#

@Test func displayNumberAndEnglishFallback() async throws {
    let api = client { body in
        if body.contains("query Candidate") {
            #expect(body.contains("skip: 911"))
            return #"{"data":{"problemsetQuestionList":{"questions":[{"frontendQuestionId":"912","titleSlug":"sort-an-array"}]}}}"#
        }
        #expect(body.contains("sort-an-array"))
        return sortArray
    }
    let problem = try await api.fetchProblem(id: "912")
    #expect(problem.id == "912")
    #expect(problem.title == "Sort an Array")
    #expect(problem.difficulty == .medium)
    #expect(problem.examples.first?.expectedOutput == "[1,2,3,5]")
    #expect(problem.swiftTemplate == nil)
}

@Test func wrongOffsetFallsBackToExactSearch() async throws {
    let api = client { body in
        if body.contains("query Candidate") {
            return #"{"data":{"problemsetQuestionList":{"questions":[{"frontendQuestionId":"913","titleSlug":"other"}]}}}"#
        }
        if body.contains("query FindProblem") {
            return #"{"data":{"problemsetQuestionList":{"questions":[{"frontendQuestionId":"1912","titleSlug":"other"},{"frontendQuestionId":"912","titleSlug":"sort-an-array"}]}}}"#
        }
        return sortArray
    }
    let problem = try await api.fetchProblem(id: "0912")
    #expect(problem.slug == "sort-an-array")
}

@Test func treeURLAndSwiftTemplate() async throws {
    let api = client { body in
        #expect(body.contains("maximum-depth-of-binary-tree"))
        #expect(!body.contains("envId"))
        return #"""
        {"data":{"question":{
            "questionFrontendId":"104","titleSlug":"maximum-depth-of-binary-tree",
            "title":"Maximum Depth of Binary Tree","translatedTitle":"二叉树的最大深度",
            "difficulty":"Easy","isPaidOnly":false,
            "content":"English","translatedContent":"<p><img src='https://example.org/tree.jpg'></p><pre>输入：root = [3,9,20,null,null,15,7]\n输出：3</pre><pre>输入：root = [1,null,2]\n输出：2</pre><ul><li>节点数 &lt;= 10<sup>4</sup></li></ul>",
            "exampleTestcaseList":["[1,null,2]","[3,9,20,null,null,15,7]"],
            "codeSnippets":[{"langSlug":"swift","code":"// TreeNode\nfunc maxDepth(_ root: TreeNode?) -> Int {}"}]
        }}}
        """#
    }
    let url = try #require(URL(string: "https://leetcode.cn/problems/maximum-depth-of-binary-tree/description/?envId=test"))
    let problem = try await api.fetchProblem(from: url)
    #expect(problem.title == "二叉树的最大深度")
    #expect(problem.content.contains("![](https://example.org/tree.jpg)"))
    #expect(problem.content.contains("节点数 <= 10^4"))
    #expect(problem.swiftTemplate == "// TreeNode\nfunc maxDepth(_ root: TreeNode?) -> Int {}")
    #expect(problem.examples.map(\.expectedOutput) == ["2", "3"])
    #expect(problem.outputParameterIndex == nil)
}

@Test func mergeOutputParameter() async throws {
    let api = client { _ in
        #"""
        {"data":{"question":{
            "questionFrontendId":"88","titleSlug":"merge-sorted-array","title":"Merge Sorted Array",
            "difficulty":"Easy","isPaidOnly":false,"metaData":"{\"output\":{\"paramindex\":0}}",
            "translatedContent":"<pre>输入：nums1 = [0], m = 0, nums2 = [1], n = 1\n输出：[1]</pre>",
            "exampleTestcaseList":["[0]\n0\n[1]\n1"]
        }}}
        """#
    }
    let problem = try await api.fetchProblem(slug: "merge-sorted-array")
    #expect(problem.outputParameterIndex == 0)
    #expect(problem.examples == [Example(inputs: ["[0]", "0", "[1]", "1"], expectedOutput: "[1]")])
}

@Test func dailyUsesShanghaiDateAndChecksIdentity() async throws {
    let now = try #require(ISO8601DateFormatter().date(from: "2026-12-17T16:00:00Z"))
    let response = #"""
    {"data":{"todayRecord":[
        {"date":"2026-12-17","question":null},
        {"date":"2026-12-18","question":{"questionFrontendId":"912","titleSlug":"sort-an-array"}}
    ]}}
    """#
    let api = client { $0.contains("todayRecord") ? response : sortArray }
    let daily = try await api.fetchDailyProblem(now: now)
    #expect(daily.date == "2026-12-18")
    #expect(daily.problem.id == "912")
    await #expect(throws: LeetCodeAPIError.missingDaily("2026-12-19")) {
        try await api.fetchDailyProblem(now: now.addingTimeInterval(86400))
    }
    let mismatch = client { $0.contains("todayRecord") ? response.replacing("912", with: "948") : sortArray }
    await #expect(throws: LeetCodeAPIError.identityMismatch) {
        try await mismatch.fetchDailyProblem(now: now)
    }
}

@Test func errorsRemainDistinct() async {
    let offline = LeetCodeClient { _ in throw URLError(.notConnectedToInternet) }
    await #expect(throws: URLError.self) { try await offline.fetchProblem(id: "1") }
    await #expect(throws: LeetCodeAPIError.invalidIdentifier) { try await offline.fetchProblem(slug: "../1") }
    await #expect(throws: LeetCodeAPIError.accessDenied) {
        try await client(status: 403) { _ in "" }.fetchProblem(slug: "restricted")
    }
    await #expect(throws: LeetCodeAPIError.accessDenied) {
        try await client { _ in sortArray.replacing("false", with: "true") }.fetchProblem(slug: "sort-an-array")
    }
    await #expect(throws: LeetCodeAPIError.graphQL(["denied"])) {
        try await client { _ in #"{"errors":[{"message":"denied"}],"data":{"question":{"isPaidOnly":true}}}"# }.fetchProblem(slug: "restricted")
    }
    await #expect(throws: LeetCodeAPIError.notFound) {
        try await client { _ in #"{"data":{"question":null}}"# }.fetchProblem(slug: "unknown")
    }
}

@Test func malformedOutputMetadataIsNotSilentlyDiscarded() async {
    let api = client { _ in
        sortArray.replacing(#""questionId":"948""#, with: #""metaData":"not-json""#)
    }
    await #expect(throws: DecodingError.self) {
        try await api.fetchProblem(slug: "sort-an-array")
    }
}
