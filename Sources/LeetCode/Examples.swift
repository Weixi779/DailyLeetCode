//
//  Examples.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Testing

/// Conversion between public example data and LeetCode's node types.
public enum Examples {
    public static func tree(_ levels: [Int?]) -> TreeNode? {
        guard let first = levels.first, let value = first else { return nil }
        let root = TreeNode(value)
        var parents = [root]
        var index = 1
        var parent = 0
        while index < levels.count && parent < parents.count {
            let node = parents[parent]
            parent += 1
            if let value = levels[index] {
                let left = TreeNode(value)
                node.left = left
                parents.append(left)
            }
            index += 1
            if index < levels.count, let value = levels[index] {
                let right = TreeNode(value)
                node.right = right
                parents.append(right)
            }
            index += 1
        }
        return root
    }

    public static func levels(_ root: TreeNode?) -> [Int?] {
        var nodes = [root]
        var visited = Set<ObjectIdentifier>()
        var index = 0
        while index < nodes.count {
            if let node = nodes[index] {
                guard visited.insert(ObjectIdentifier(node)).inserted else {
                    Issue.record("返回的树中有环或多个位置引用同一节点")
                    return []
                }
                nodes.append(node.left)
                nodes.append(node.right)
            }
            index += 1
        }
        while case .some(nil) = nodes.last {
            nodes.removeLast()
        }
        return nodes.map { $0?.val }
    }

    public static func list(_ values: [Int]) -> ListNode? {
        values.reversed().reduce(nil) { ListNode($1, $0) }
    }

    public static func values(_ head: ListNode?) -> [Int] {
        var values: [Int] = []
        var visited = Set<ObjectIdentifier>()
        var node = head
        while let current = node {
            guard visited.insert(ObjectIdentifier(current)).inserted else {
                Issue.record("返回的链表中有环")
                return []
            }
            values.append(current.val)
            node = current.next
        }
        return values
    }
}
