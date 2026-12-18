//
//  LT0088+Examples.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Testing

extension LT0088 {
    static func verify(_ solve: (inout [Int], Int, [Int], Int) -> Void) {
        var first = [1, 2, 3, 0, 0, 0]
        solve(&first, 3, [2, 5, 6], 3)
        #expect(first == [1, 2, 2, 3, 5, 6], "示例 1 · [1,2,3,0,0,0], 3, [2,5,6], 3")

        var second = [1]
        solve(&second, 1, [], 0)
        #expect(second == [1], "示例 2 · [1], 1, [], 0")

        var third = [0]
        solve(&third, 0, [1], 1)
        #expect(third == [1], "示例 3 · [0], 0, [1], 1")
    }
}
