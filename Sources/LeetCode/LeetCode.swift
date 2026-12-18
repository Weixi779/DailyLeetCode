//
//  LeetCode.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

/// Checks this method against the enclosing problem's shared examples.
@attached(peer, names: suffixed(Examples))
public macro Solution() = #externalMacro(module: "LeetCodeMacros", type: "SolutionMacro")

/// A solution whose entire body is this call is skipped by @Solution.
public func unimplemented() -> Never {
    fatalError("未作答")
}
