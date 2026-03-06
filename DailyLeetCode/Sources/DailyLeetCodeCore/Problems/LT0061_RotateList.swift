    
import Foundation

/// # LeetCode 61. Rotate List
/// ## 旋转链表
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/rotate-list/
///
/// ## 描述
/// 给你一个链表的头节点 `head` ，旋转链表，将链表每个节点向右移动 `k` 个位置。
///
/// **示例 1：**
/// ![](https://assets.leetcode.com/uploads/2020/11/13/rotate1.jpg)
///
/// ```
///
/// 输入：head = [1,2,3,4,5], k = 2
/// 输出：[4,5,1,2,3]
/// ```
///
/// **示例 2：**
/// ![](https://assets.leetcode.com/uploads/2020/11/13/roate2.jpg)
///
/// ```
///
/// 输入：head = [0,1,2], k = 4
/// 输出：[2,0,1]
/// ```
///
/// **提示：**
///
/// * 链表中节点的数目在范围 `[0, 500]` 内
/// * `-100 <= Node.val <= 100`
/// * `0 <= k <= 2 * 10<sup>9</sup>`
public struct LT0061RotateList: LeetCodeTask {
    public let id = "0061"
    public let title = "旋转链表"
    public let url = URL(string: "https://leetcode.cn/problems/rotate-list/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false
    
    public init() {}
    
    func totalListCount(_ head: ListNode?) -> Int {
        let dummy: ListNode? = ListNode(-1, head)
        var node = dummy
        var count = 0
        
        while let next = node?.next {
            node = next
            count += 1
        }
        
        return count
    }
    
    func reverseList(_ head: ListNode?) -> ListNode? {
        let dummy: ListNode? = .init(-1, head)
        let node = head
        
        while let next = node?.next {
            node?.next = next.next
            next.next = dummy?.next
            dummy?.next = next
        }
        
        return dummy?.next
    }
    
    func rotateRight(_ head: ListNode?, _ k: Int) -> ListNode? {
        let count = totalListCount(head)
        
        guard count > 1 else { return head }
        
        let step = k % count
        guard step != 0 else { return head }
        
        let start = reverseList(head)
        var node = start
        
        for _ in 1..<step {
            node = node?.next
        }
        
        let head2 = node?.next
        node?.next = nil
        
        let list1 = reverseList(start)
        let list2 = reverseList(head2)
        
        start?.next = list2
        
        return list1
    }
    // 1 2 3 4 5
    // 5 4 3 2 1
    // 5 4 | 3 2 1
    // 4 5 | 1 2 3
    
}
