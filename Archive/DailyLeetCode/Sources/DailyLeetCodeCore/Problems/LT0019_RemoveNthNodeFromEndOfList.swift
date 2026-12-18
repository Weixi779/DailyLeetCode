import Foundation

/// # LeetCode 19. Remove Nth Node From End of List
/// ## 删除链表的倒数第 N 个结点
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/remove-nth-node-from-end-of-list/
///
/// ## 描述
/// 给你一个链表，删除链表的倒数第 `n` 个结点，并且返回链表的头结点。
///
/// **示例 1：**
/// ![](https://assets.leetcode.com/uploads/2020/10/03/remove_ex1.jpg)
///
/// ```
///
/// 输入：head = [1,2,3,4,5], n = 2
/// 输出：[1,2,3,5]
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：head = [1], n = 1
/// 输出：[]
/// ```
///
/// **示例 3：**
///
/// ```
///
/// 输入：head = [1,2], n = 1
/// 输出：[1]
/// ```
///
/// **提示：**
///
/// * 链表中结点的数目为 `sz`
/// * `1 <= sz <= 30`
/// * `0 <= Node.val <= 100`
/// * `1 <= n <= sz`
///
/// **进阶：**你能尝试使用一趟扫描实现吗？
public struct LT0019RemoveNthNodeFromEndOfList: LeetCodeTask {
    public let id = "0019"
    public let title = "删除链表的倒数第 N 个结点"
    public let url = URL(string: "https://leetcode.cn/problems/remove-nth-node-from-end-of-list/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func removeNthFromEnd(_ head: ListNode?, _ n: Int) -> ListNode? {
        let dummy = ListNode(-1, head)
        var fast: ListNode? = dummy
        var slow: ListNode? = dummy

        for _ in 0..<n {
            fast = fast?.next
        }

        while fast?.next != nil {
            fast = fast?.next
            slow = slow?.next
        }

        slow?.next = slow?.next?.next
        return dummy.next
    }
}
