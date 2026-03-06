//
//  ListNode.swift
//  DailyLeetCode
//
//  Created by 孙世伟 on 2026/3/5.
//

import Foundation

/// Definition for singly-linked list.
public class ListNode {
    
    public var val: Int
    
    public var next: ListNode?
    
    public init() { self.val = 0; self.next = nil; }
    public init(_ val: Int) { self.val = val; self.next = nil; }
    public init(_ val: Int, _ next: ListNode?) { self.val = val; self.next = next; }
}
