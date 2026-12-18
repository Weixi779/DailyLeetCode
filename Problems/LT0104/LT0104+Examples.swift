//
//  LT0104+Examples.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import LeetCode
import Testing

extension LT0104 {
    static func verify(_ solve: (TreeNode?) -> Int) {
        let first = Examples.tree([3, 9, 20, nil, nil, 15, 7])
        #expect(solve(first) == 3, "示例 1 · [3,9,20,null,null,15,7]")
        let second = Examples.tree([1, nil, 2])
        #expect(solve(second) == 2, "示例 2 · [1,null,2]")
    }
}
