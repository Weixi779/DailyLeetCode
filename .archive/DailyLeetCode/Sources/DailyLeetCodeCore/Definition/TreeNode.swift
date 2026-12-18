//
//  TreeNode.swift
//  DailyLeetCode
//
//  Created by 孙世伟 on 2026/3/10.
//

import Foundation

public class TreeNode {
    
    public var val: Int
    
    public var left: TreeNode?
    
    public var right: TreeNode?
    
    public init() { self.val = 0; self.left = nil; self.right = nil; }
    public init(_ val: Int) { self.val = val; self.left = nil; self.right = nil; }
    public init(_ val: Int, _ left: TreeNode?, _ right: TreeNode?) {
        self.val = val
        self.left = left
        self.right = right
    }
}
