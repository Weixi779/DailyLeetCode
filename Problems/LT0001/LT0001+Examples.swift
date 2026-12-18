//
//  LT0001+Examples.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Testing

extension LT0001 {
    static func verify(_ solve: ([Int], Int) -> [Int]) {
        #expect(solve([2, 7, 11, 15], 9) == [0, 1], "示例 1 · [2,7,11,15], 9")
        #expect(solve([3, 2, 4], 6) == [1, 2], "示例 2 · [3,2,4], 6")
        #expect(solve([3, 3], 6) == [0, 1], "示例 3 · [3,3], 6")
    }
}
