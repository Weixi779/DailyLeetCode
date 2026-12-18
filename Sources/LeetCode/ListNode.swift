//
//  ListNode.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

public class ListNode {
    public var val: Int
    public var next: ListNode?

    public init() { val = 0 }
    public init(_ val: Int) { self.val = val }
    public init(_ val: Int, _ next: ListNode?) {
        self.val = val
        self.next = next
    }
}
