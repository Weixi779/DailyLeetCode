//
//  LT0002+Examples.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import LeetCode
import Testing

extension LT0002 {
    static func verify(_ solve: (ListNode?, ListNode?) -> ListNode?) {
        let firstInput0 = Examples.list([2, 4, 3])
        let firstInput1 = Examples.list([5, 6, 4])
        #expect(Examples.values(solve(firstInput0, firstInput1)) == [7, 0, 8], "示例 1 · [2,4,3], [5,6,4]")
        let secondInput0 = Examples.list([0])
        let secondInput1 = Examples.list([0])
        #expect(Examples.values(solve(secondInput0, secondInput1)) == [0], "示例 2 · [0], [0]")
        let thirdInput0 = Examples.list([9, 9, 9, 9, 9, 9, 9])
        let thirdInput1 = Examples.list([9, 9, 9, 9])
        #expect(Examples.values(solve(thirdInput0, thirdInput1)) == [8, 9, 9, 9, 0, 0, 0, 1], "示例 3 · [9,9,9,9,9,9,9], [9,9,9,9]")
    }
}
