//
//  GraphQL.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation

enum GraphQL {
    static let problem = """
    query GetProblem($slug: String!) {
      question(titleSlug: $slug) {
        questionFrontendId titleSlug title translatedTitle difficulty isPaidOnly
        content translatedContent exampleTestcaseList metaData codeSnippets { langSlug code }
      }
    }
    """

    static func candidate(at offset: Int) -> String {
        """
        query Candidate {
          problemsetQuestionList(categorySlug: "", limit: 1, skip: \(offset),
                                 filters: {orderBy: FRONTEND_ID, sortOrder: ASCENDING}) {
            questions { frontendQuestionId titleSlug }
          }
        }
        """
    }

    static let search = """
    query FindProblem($id: String!) {
      problemsetQuestionList(categorySlug: "", limit: 50, skip: 0, filters: {searchKeywords: $id}) {
        questions { frontendQuestionId titleSlug }
      }
    }
    """

    static let daily = """
    query Daily { todayRecord { date question { questionFrontendId titleSlug } } }
    """

    struct Request: Encodable {
        let query: String
        let variables: [String: String]
    }

    struct Response: Decodable {
        let payload: Payload

        private enum CodingKeys: CodingKey { case data, errors }

        init(from decoder: Decoder) throws {
            let fields = try decoder.container(keyedBy: CodingKeys.self)
            // GraphQL may include incomplete data alongside a query error.
            if let failures = try fields.decodeIfPresent([Failure].self, forKey: .errors), !failures.isEmpty {
                throw LeetCodeAPIError.graphQL(failures.map(\.message))
            }
            guard let data = try fields.decodeIfPresent(Payload.self, forKey: .data) else {
                throw LeetCodeAPIError.invalidResponse
            }
            payload = data
        }

        private struct Failure: Decodable {
            let message: String
        }
    }

    struct Payload: Decodable {
        let question: Question?
        let problemsetQuestionList: SearchResult?
        let todayRecord: [Record]?
    }

    struct SearchResult: Decodable {
        struct Match: Decodable {
            let frontendQuestionId: String
            let titleSlug: String
        }
        let questions: [Match]
    }

    struct Record: Decodable {
        struct Reference: Decodable {
            let questionFrontendId: String
            let titleSlug: String
        }
        let date: String
        let question: Reference?
    }

    struct Question: Decodable {
        struct Snippet: Decodable {
            let langSlug: String
            let code: String
        }

        let questionFrontendId: String
        let titleSlug: String
        let title: String
        let translatedTitle: String?
        let difficulty: String
        let isPaidOnly: Bool
        let content: String?
        let translatedContent: String?
        let exampleTestcaseList: [String]?
        let codeSnippets: [Snippet]?
        let metaData: String?
    }

    struct Metadata: Decodable {
        struct Output: Decodable {
            let paramindex: Int?
        }
        let output: Output?
    }
}

extension GraphQL.Question {
    func problem() throws -> Problem {
        guard !isPaidOnly else { throw LeetCodeAPIError.accessDenied }
        guard !questionFrontendId.isEmpty,
              let difficulty = Difficulty(rawValue: difficulty.lowercased()),
              let html = translatedContent.nonblank ?? content.nonblank
        else { throw LeetCodeAPIError.invalidResponse }

        let statement = try Statement(html: html)
        let metadata = try metaData.nonblank.map {
            try JSONDecoder().decode(GraphQL.Metadata.self, from: Data($0.utf8))
        }
        if let index = metadata?.output?.paramindex, index < 0 {
            throw LeetCodeAPIError.invalidResponse
        }
        return Problem(
            id: questionFrontendId,
            slug: titleSlug,
            title: translatedTitle.nonblank ?? title,
            difficulty: difficulty,
            content: statement.markdown,
            examples: statement.examples(for: exampleTestcaseList ?? []),
            swiftTemplate: (codeSnippets?.first { $0.langSlug == "swift" }?.code).nonblank,
            outputParameterIndex: metadata?.output?.paramindex
        )
    }
}

private extension Optional where Wrapped == String {
    var nonblank: String? {
        flatMap { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : $0 }
    }
}
