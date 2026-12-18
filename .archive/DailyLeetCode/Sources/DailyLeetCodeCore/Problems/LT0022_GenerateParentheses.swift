import Foundation

/// # LeetCode 22. Generate Parentheses
/// ## 括号生成
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/generate-parentheses/
///
/// ## 描述
/// 数字 `n` 代表生成括号的对数，请你设计一个函数，用于能够生成所有可能的并且 **有效的** 括号组合。
///
/// **示例 1：**
///
/// ```
///
/// 输入：n = 3
/// 输出：["((()))","(()())","(())()","()(())","()()()"]
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：n = 1
/// 输出：["()"]
/// ```
///
/// **提示：**
///
/// * `1 <= n <= 8`
public struct LT0022GenerateParentheses: LeetCodeTask {
    public let id = "0022"
    public let title = "括号生成"
    public let url = URL(string: "https://leetcode.cn/problems/generate-parentheses/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}
    
    public func run() {
        print(generateParenthesis(3))
    }

    func generateParenthesis(_ n: Int) -> [String] {
        let totalCount = n
        var leftCount = 0, rightCount = 0
        var result = [String]()
        var temp = ""
        
        func dfs() {
            if leftCount == totalCount, rightCount == totalCount {
                result.append(temp)
                return
            }
            
            if leftCount < totalCount {
                temp.append("(")
                leftCount += 1
                dfs()
                temp.removeLast()
                leftCount -= 1
            }
            
            if rightCount < leftCount {
                temp.append(")")
                rightCount += 1
                dfs()
                temp.removeLast()
                rightCount -= 1
            }
        }
        
        dfs()
        
        return result
    }
}
