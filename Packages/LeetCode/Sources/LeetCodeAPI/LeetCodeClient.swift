//
//  LeetCodeClient.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation

public enum LeetCodeAPIError: Error, Equatable, LocalizedError {
    case invalidIdentifier
    case notFound
    case identityMismatch
    case accessDenied
    case http(Int)
    case graphQL([String])
    case invalidResponse
    case missingDaily(String)

    public var errorDescription: String? {
        switch self {
        case .invalidIdentifier: "请检查题号、题目链接或 slug"
        case .notFound: "没有找到完全匹配的题目"
        case .identityMismatch: "平台返回的题号或 slug 与请求不符"
        case .accessDenied: "该题需要访问权限，无法匿名读取"
        case .http(let status): "力扣请求失败（HTTP \(status)）"
        case .graphQL(let messages): messages.joined(separator: "\n")
        case .invalidResponse: "无法读取力扣响应"
        case .missingDaily(let day): "无法确认中国站 \(day) 的每日一题"
        }
    }
}

public struct LeetCodeClient: Sendable {
    typealias Transport = @Sendable (URLRequest) async throws -> (Data, URLResponse)
    private let transport: Transport

    public init() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpCookieStorage = nil
        configuration.urlCredentialStorage = nil
        let session = URLSession(configuration: configuration)
        transport = { try await session.data(for: $0) }
    }

    init(transport: @escaping Transport) {
        self.transport = transport
    }

    public func fetchProblem(from url: URL) async throws -> Problem {
        try await fetchProblem(slug: Self.slug(from: url))
    }

    public static func slug(from url: URL) throws -> String {
        let path = url.pathComponents
        guard ["https", "http"].contains(url.scheme?.lowercased()),
              ["leetcode.cn", "leetcode.com", "www.leetcode.cn", "www.leetcode.com"].contains(url.host?.lowercased()),
              path.count >= 3, path[1] == "problems"
        else { throw LeetCodeAPIError.invalidIdentifier }
        return path[2]
    }

    public func fetchProblem(slug: String) async throws -> Problem {
        try await fetch(slug: slug, expectedID: nil)
    }

    public func fetchProblem(id: String) async throws -> Problem {
        var id = id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !id.isEmpty else { throw LeetCodeAPIError.invalidIdentifier }
        // Keyword search for short IDs such as "1" can omit the exact hit.
        // An offset is only a hint. Never assume the catalog has no gaps.
        if let number = Int32(id) {
            guard number > 0 else { throw LeetCodeAPIError.invalidIdentifier }
            id = String(number)
            let page = try await request(GraphQL.candidate(at: Int(number) - 1))
            if let candidate = page.problemsetQuestionList?.questions.first,
               candidate.frontendQuestionId == id {
                return try await fetch(slug: candidate.titleSlug, expectedID: id)
            }
        }
        let result = try await request(GraphQL.search, variables: ["id": id])
        guard let matches = result.problemsetQuestionList?.questions else { throw LeetCodeAPIError.invalidResponse }
        let exact = matches.filter { $0.frontendQuestionId == id }
        guard exact.count == 1, let match = exact.first else { throw LeetCodeAPIError.notFound }
        return try await fetch(slug: match.titleSlug, expectedID: id)
    }

    public func fetchDailyProblem() async throws -> DailyProblem {
        try await fetchDailyProblem(now: Date())
    }

    func fetchDailyProblem(now: Date) async throws -> DailyProblem {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "Asia/Shanghai")
        formatter.dateFormat = "yyyy-MM-dd"
        let day = formatter.string(from: now)
        let result = try await request(GraphQL.daily)
        let records = result.todayRecord?.filter { $0.date == day } ?? []
        guard records.count == 1, let reference = records.first?.question else {
            throw LeetCodeAPIError.missingDaily(day)
        }
        let problem = try await fetch(slug: reference.titleSlug, expectedID: reference.questionFrontendId)
        return DailyProblem(date: day, problem: problem)
    }

    private func fetch(slug: String, expectedID: String?) async throws -> Problem {
        guard slug.wholeMatch(of: /[A-Za-z0-9][A-Za-z0-9_-]*/) != nil else {
            throw LeetCodeAPIError.invalidIdentifier
        }
        let result = try await request(GraphQL.problem, variables: ["slug": slug])
        guard let question = result.question else { throw LeetCodeAPIError.notFound }
        guard question.titleSlug == slug, expectedID == nil || question.questionFrontendId == expectedID else {
            throw LeetCodeAPIError.identityMismatch
        }
        return try question.problem()
    }

    private func request(_ query: String, variables: [String: String] = [:]) async throws -> GraphQL.Payload {
        var request = URLRequest(url: URL(string: "https://leetcode.cn/graphql/")!, timeoutInterval: 20)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("https://leetcode.cn/", forHTTPHeaderField: "Referer")
        request.httpBody = try JSONEncoder().encode(GraphQL.Request(query: query, variables: variables))

        let (data, response) = try await transport(request)
        guard let http = response as? HTTPURLResponse else { throw LeetCodeAPIError.invalidResponse }
        switch http.statusCode {
        case 200..<300: break
        case 401, 403: throw LeetCodeAPIError.accessDenied
        default: throw LeetCodeAPIError.http(http.statusCode)
        }
        return try JSONDecoder().decode(GraphQL.Response.self, from: data).payload
    }
}
