import Foundation

/// # LeetCode 2. Add Two Numbers
/// ## 两数相加
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/add-two-numbers/
///
/// ## 描述
/// 给你两个 **非空** 的链表，表示两个非负的整数。它们每位数字都是按照 **逆序** 的方式存储的，并且每个节点只能存储 **一位** 数字。
///
/// 请你将两个数相加，并以相同形式返回一个表示和的链表。
///
/// 你可以假设除了数字 0 之外，这两个数都不会以 0 开头。
///
/// **示例 1：**
/// ![](https://assets.leetcode.cn/aliyun-lc-upload/uploads/2021/01/02/addtwonumber1.jpg)
///
/// ```
///
/// 输入：l1 = [2,4,3], l2 = [5,6,4]
/// 输出：[7,0,8]
/// 解释：342 + 465 = 807.
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：l1 = [0], l2 = [0]
/// 输出：[0]
/// ```
///
/// **示例 3：**
///
/// ```
///
/// 输入：l1 = [9,9,9,9,9,9,9], l2 = [9,9,9,9]
/// 输出：[8,9,9,9,0,0,0,1]
/// ```
///
/// **提示：**
///
/// * 每个链表中的节点数在范围 `[1, 100]` 内
/// * `0 <= Node.val <= 9`
/// * 题目数据保证列表表示的数字不含前导零
public struct LT0002AddTwoNumbers: LeetCodeTask {
    public let id = "0002"
    public let title = "两数相加"
    public let url = URL(string: "https://leetcode.cn/problems/add-two-numbers/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func addTwoNumbers(_ l1: ListNode?, _ l2: ListNode?) -> ListNode? {
        let dummy = ListNode(-1)
        var node: ListNode? = dummy
        
        var lastNumber = 0
        var node1 = l1
        var node2 = l2
        
        while node1 != nil || node2 != nil {
            let value1 = node1?.val ?? 0
            let value2 = node2?.val ?? 0
            let newValue = value1 + value2 + lastNumber
            lastNumber = newValue / 10 > 0 ? 1 : 0
            let newNode = ListNode(newValue % 10)
            node?.next = newNode
            node = node?.next
            node1 = node1?.next
            node2 = node2?.next
        }
        
        return dummy.next
    }
}
