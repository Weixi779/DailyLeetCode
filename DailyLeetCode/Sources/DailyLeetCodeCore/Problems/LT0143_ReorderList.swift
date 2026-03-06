import Foundation

/// # LeetCode 143. Reorder List
/// ## 重排链表
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/reorder-list/
///
/// ## 描述
/// 给定一个单链表 `L` 的头节点 `head` ，单链表 `L` 表示为：
///
/// ```
///
/// L0 → L1 → … → Ln - 1 → Ln
/// ```
///
/// 请将其重新排列后变为：
///
/// ```
///
/// L0 → Ln → L1 → Ln - 1 → L2 → Ln - 2 → …
/// ```
///
/// 不能只是单纯的改变节点内部的值，而是需要实际的进行节点交换。
///
/// **示例 1：**
///
/// ![](https://pic.leetcode.cn/1626420311-PkUiGI-image.png)
///
/// ```
///
/// 输入：head = [1,2,3,4]
/// 输出：[1,4,2,3]
/// ```
///
/// **示例 2：**
///
/// ![](https://pic.leetcode.cn/1626420320-YUiulT-image.png)
///
/// ```
///
/// 输入：head = [1,2,3,4,5]
/// 输出：[1,5,2,4,3]
/// ```
///
/// **提示：**
///
/// * 链表的长度范围为 `[1, 5 * 10<sup>4</sup>]`
/// * `1 <= node.val <= 1000`
public struct LT0143ReorderList: LeetCodeTask {
    public let id = "0143"
    public let title = "重排链表"
    public let url = URL(string: "https://leetcode.cn/problems/reorder-list/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func midNode(_ head: ListNode?) -> ListNode? {
        var slow = head
        var fast = head
        
        while fast?.next?.next != nil {
            slow = slow?.next
            fast = fast?.next?.next
        }
        
        return slow
    }
    
    func reversedList(_ head: ListNode?) -> ListNode? {
        let dummy = ListNode(-1, head)
        let node = head
        
        while let next = node?.next {
            node?.next = next.next
            next.next = dummy.next
            dummy.next = next
        }
        
        return dummy.next
    }

    @discardableResult
    func mergeList(_ head1: ListNode?, _ head2: ListNode?) -> ListNode? {
        let dummy: ListNode? = ListNode(-1)
        var node = dummy
        var list1 = head1
        var list2 = head2
        
        while list1 != nil, list2 != nil {
            let next1 = list1?.next
            let next2 = list2?.next
            node?.next = list1
            node?.next?.next = list2
            node = node?.next?.next
            list1 = next1
            list2 = next2
        }
        
        node?.next = list1 ?? list2
        
        return dummy?.next
    }
    
    func reorderList(_ head: ListNode?) {
        let mid = midNode(head)
        var head2 = mid?.next
        mid?.next = nil
        head2 = reversedList(head2)
        
        mergeList(head, head2)
    }
}
