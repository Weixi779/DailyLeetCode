//
//  Problem.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

public struct Problem: Sendable {
    public let id: String
    public let slug: String
    public let title: String
    public let difficulty: Difficulty
    public let content: String
    public let examples: [Example]
    public let swiftTemplate: String?
    public let outputParameterIndex: Int?
}

public struct Example: Equatable, Sendable {
    public let inputs: [String]
    public let expectedOutput: String?
}

public enum Difficulty: String, Sendable {
    case easy, medium, hard
}

public struct DailyProblem: Sendable {
    /// Calendar day on leetcode.cn in yyyy-MM-dd format.
    public let date: String
    public let problem: Problem
}
