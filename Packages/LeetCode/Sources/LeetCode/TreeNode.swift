//
//  TreeNode.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

public class TreeNode {
    public var val: Int
    public var left: TreeNode?
    public var right: TreeNode?

    public init() { val = 0 }
    public init(_ val: Int) { self.val = val }
    public init(_ val: Int, _ left: TreeNode?, _ right: TreeNode?) {
        self.val = val
        self.left = left
        self.right = right
    }
}
