//
//  NodesTests.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import LeetCode
import Testing

@Test func sparseTree() {
    let root = Examples.tree([1, nil, 2, 3])
    #expect(root?.left == nil)
    #expect(root?.right?.left?.val == 3)
    #expect(Examples.levels(root) == [1, nil, 2, 3])
    #expect(Examples.levels(Examples.tree([])).isEmpty)
    #expect(Examples.tree([nil]) == nil)
}

@Test func freshList() {
    let first = Examples.list([1, 2])
    first?.next?.val = 3
    #expect(Examples.values(first) == [1, 3])
    #expect(Examples.values(Examples.list([1, 2])) == [1, 2])
    #expect(Examples.values(Examples.list([])).isEmpty)
}

@Test func repeatedReferencesFailEvenWhenExpectingEmptyOutput() {
    let head = ListNode(1)
    head.next = head
    defer { head.next = nil }
    withKnownIssue("链表自环") { _ = Examples.values(head) }

    let root = TreeNode(1)
    root.left = TreeNode(1)
    root.left?.right = root
    defer { root.left?.right = nil }
    withKnownIssue("子节点指向祖先") { _ = Examples.levels(root) }
    #expect(Examples.values(Examples.list([1, 1])) == [1, 1])
    #expect(Examples.levels(Examples.tree([1, 1, 1])) == [1, 1, 1])
}
