import Foundation

/// # LeetCode 79. Word Search
/// ## 单词搜索
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/word-search/
///
/// ## 描述
/// 给定一个 `m x n` 二维字符网格 `board` 和一个字符串单词 `word` 。如果 `word` 存在于网格中，返回 `true` ；否则，返回 `false` 。
///
/// 单词必须按照字母顺序，通过相邻的单元格内的字母构成，其中“相邻”单元格是那些水平相邻或垂直相邻的单元格。同一个单元格内的字母不允许被重复使用。
///
/// **示例 1：**
/// ![](https://assets.leetcode.com/uploads/2020/11/04/word2.jpg)
///
/// ```
///
/// 输入：board = [['A','B','C','E'],['S','F','C','S'],['A','D','E','E']], word = "ABCCED"
/// 输出：true
/// ```
///
/// **示例 2：**
/// ![](https://assets.leetcode.com/uploads/2020/11/04/word-1.jpg)
///
/// ```
///
/// 输入：board = [['A','B','C','E'],['S','F','C','S'],['A','D','E','E']], word = "SEE"
/// 输出：true
/// ```
///
/// **示例 3：**
/// ![](https://assets.leetcode.com/uploads/2020/10/15/word3.jpg)
///
/// ```
///
/// 输入：board = [['A','B','C','E'],['S','F','C','S'],['A','D','E','E']], word = "ABCB"
/// 输出：false
/// ```
///
/// **提示：**
///
/// * `m == board.length`
/// * `n = board[i].length`
/// * `1 <= m, n <= 6`
/// * `1 <= word.length <= 15`
/// * `board` 和 `word` 仅由大小写英文字母组成
///
/// **进阶：**你可以使用搜索剪枝的技术来优化解决方案，使其在 `board` 更大的情况下可以更快解决问题？
public struct LT0079WordSearch: LeetCodeTask {
    public let id = "0079"
    public let title = "单词搜索"
    public let url = URL(string: "https://leetcode.cn/problems/word-search/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func exist(_ board: [[Character]], _ word: String) -> Bool {
        let rows = board.count
        let cols = board[0].count
        
        let chars = Array(word)
        var visited = Array(repeating: Array(repeating: false, count: cols), count: rows)
        
        func dfs(_ row: Int, _ col: Int, _ index: Int) -> Bool {
            guard row >= 0, col >= 0, row < rows, col < cols, !visited[row][col] else {
                return false
            }
            
            guard board[row][col] == chars[index] else {
                return false
            }
            
            if index == word.count - 1 {
                return true
            }
            
            visited[row][col] = true
            
            let found = dfs(row + 1, col, index + 1) ||
            dfs(row, col + 1, index + 1) ||
            dfs(row - 1, col, index + 1) ||
            dfs(row, col - 1, index + 1)
            
            visited[row][col] = false
            
            return found
        }
        
        for row in 0..<rows {
            for col in 0..<cols {
                if dfs(row, col, 0) {
                    return true
                }
            }
        }
        
        return false
    }
}
