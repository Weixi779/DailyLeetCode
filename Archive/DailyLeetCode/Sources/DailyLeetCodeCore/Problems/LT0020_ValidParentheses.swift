import Foundation

/// # LeetCode 20. Valid Parentheses
/// ## 有效的括号
///
/// - 难度: 简单
/// - 链接: https://leetcode.cn/problems/valid-parentheses/
///
/// ## 描述
/// 给定一个只包括 `'('`，`')'`，`'{'`，`'}'`，`'['`，`']'` 的字符串 `s` ，判断字符串是否有效。
///
/// 有效字符串需满足：
///
/// 1. 左括号必须用相同类型的右括号闭合。
/// 2. 左括号必须以正确的顺序闭合。
/// 3. 每个右括号都有一个对应的相同类型的左括号。
///
/// **示例 1：**
///
/// **输入：**s = "()"
///
/// **输出：**true
///
/// **示例 2：**
///
/// **输入：**s = "()\[\]{}"
///
/// **输出：**true
///
/// **示例 3：**
///
/// **输入：**s = "(\]"
///
/// **输出：**false
///
/// **示例 4：**
///
/// **输入：**s = "(\[\])"
///
/// **输出：**true
///
/// **示例 5：**
///
/// **输入：**s = "(\[)\]"
///
/// **输出：**false
///
/// **提示：**
///
/// * `1 <= s.length <= 10<sup>4</sup>`
/// * `s` 仅由括号 `'()[]{}'` 组成
public struct LT0020ValidParentheses: LeetCodeTask {
    public let id = "0020"
    public let title = "有效的括号"
    public let url = URL(string: "https://leetcode.cn/problems/valid-parentheses/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func isValid(_ s: String) -> Bool {
        let map: [Character: Character] = [")": "(", "]": "[", "}": "{"]
        
        var stack = [Character]()
        
        for char in [Character](s) {
            if let value = map[char] {
                if value == stack.last {
                    stack.removeLast()
                } else {
                    return false
                }
            } else {
                stack.append(char)
            }
        }
        
        return stack.isEmpty
    }
}
