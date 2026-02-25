import Foundation

/// # LeetCode 130. Surrounded Regions
/// ## 被围绕的区域
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/surrounded-regions/
///
/// ## 描述
/// 给你一个 `m x n` 的矩阵 `board` ，由若干字符 `'X'` 和 `'O'` 组成，**捕获** 所有 **被围绕的区域**：
///
/// * **连接：**一个单元格与水平或垂直方向上相邻的单元格连接。
/// * **区域：连接所有** `'O'` 的单元格来形成一个区域。
/// * **围绕：**如果一个区域中的所有 `'O'` 单元格都不在棋盘的边缘，则该区域被包围。这样的区域 **完全** 被 `'X'` 单元格包围。
///
/// 通过 **原地** 将输入矩阵中的所有 `'O'` 替换为 `'X'` 来 **捕获被围绕的区域**。你不需要返回任何值。
///
/// **示例 1：**
///
/// **输入：**board = \[\['X','X','X','X'\],\['X','O','O','X'\],\['X','X','O','X'\],\['X','O','X','X'\]\]
///
/// **输出：**\[\['X','X','X','X'\],\['X','X','X','X'\],\['X','X','X','X'\],\['X','O','X','X'\]\]
///
/// **解释：**
/// ![](https://pic.leetcode.cn/1718167191-XNjUTG-image.png)
///
/// 在上图中，底部的区域没有被捕获，因为它在 board 的边缘并且不能被围绕。
///
/// **示例 2：**
///
/// **输入：**board = \[\['X'\]\]
///
/// **输出：**\[\['X'\]\]
///
/// **提示：**
///
/// * `m == board.length`
/// * `n == board[i].length`
/// * `1 <= m, n <= 200`
/// * `board[i][j]` 为 `'X'` 或 `'O'`
public struct LT0130SurroundedRegions: LeetCodeTask {
    public let id = "0130"
    public let title = "被围绕的区域"
    public let url = URL(string: "https://leetcode.cn/problems/surrounded-regions/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func solve(_ board: inout [[Character]]) {
        let rows = board.count
        let cols = board[0].count
        
        // 从边缘检测不可变的 O
        func dfs(_ row: Int, _ col: Int) {
            guard row >= 0, col >= 0, row < rows, col < cols else {
                return
            }
            
            guard board[row][col] == "O" else {
                return
            }
            
            board[row][col] = "#"
            
            dfs(row + 1, col)
            dfs(row, col + 1)
            dfs(row - 1, col)
            dfs(row, col - 1)
        }
        
        for row in 0..<rows {
            dfs(row, 0)
            dfs(row, cols - 1)
        }
        
        for col in 0..<cols {
            dfs(0, col)
            dfs(rows - 1, col)
        }
        
        for row in 0..<rows {
            for col in 0..<cols {
                if board[row][col] == "O" {
                    board[row][col] = "X"
                } else if board[row][col] == "#" {
                    board[row][col] = "O"
                }
            }
        }
    }
}
