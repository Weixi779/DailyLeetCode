import Foundation

/// # LeetCode 206. Reverse Linked List
/// ## 反转链表
///
/// - 难度: 简单
/// - 链接: https://leetcode.cn/problems/reverse-linked-list/
///
/// ## 描述
/// 给你单链表的头节点 `head` ，请你反转链表，并返回反转后的链表。
/// **示例 1：**
/// ![](https://assets.leetcode.com/uploads/2021/02/19/rev1ex1.jpg)
///
/// ```
///
/// 输入：head = [1,2,3,4,5]
/// 输出：[5,4,3,2,1]
/// ```
///
/// **示例 2：**
/// ![](https://assets.leetcode.com/uploads/2021/02/19/rev1ex2.jpg)
///
/// ```
///
/// 输入：head = [1,2]
/// 输出：[2,1]
/// ```
///
/// **示例 3：**
///
/// ```
///
/// 输入：head = []
/// 输出：[]
/// ```
///
/// **提示：**
///
/// * 链表中节点的数目范围是 `[0, 5000]`
/// * `-5000 <= Node.val <= 5000`
///
/// **进阶：**链表可以选用迭代或递归方式完成反转。你能否用两种方法解决这道题？
public struct LT0206ReverseLinkedList: LeetCodeTask {
    public let id = "0206"
    public let title = "反转链表"
    public let url = URL(string: "https://leetcode.cn/problems/reverse-linked-list/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func reverseList(_ head: ListNode?) -> ListNode? {
        let dummy: ListNode? = ListNode(-1, head)
        let node: ListNode? = head

        while let next = node?.next {
            node?.next = next.next
            next.next = dummy?.next
            dummy?.next = next
        }
        
        return dummy?.next
    }
}
