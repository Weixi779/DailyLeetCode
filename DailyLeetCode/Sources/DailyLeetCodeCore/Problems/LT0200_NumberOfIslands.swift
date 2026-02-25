import Foundation

/// # LeetCode 200. Number of Islands
/// ## 岛屿数量
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/number-of-islands/
///
/// ## 描述
/// 给你一个由 `'1'`（陆地）和 `'0'`（水）组成的的二维网格，请你计算网格中岛屿的数量。
///
/// 岛屿总是被水包围，并且每座岛屿只能由水平方向和/或竖直方向上相邻的陆地连接形成。
///
/// 此外，你可以假设该网格的四条边均被水包围。
///
/// **示例 1：**
///
/// ```
///
/// 输入：grid = [
///   ['1','1','1','1','0'],
///   ['1','1','0','1','0'],
///   ['1','1','0','0','0'],
///   ['0','0','0','0','0']
/// ]
/// 输出：1
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：grid = [
///   ['1','1','0','0','0'],
///   ['1','1','0','0','0'],
///   ['0','0','1','0','0'],
///   ['0','0','0','1','1']
/// ]
/// 输出：3
/// ```
///
/// **提示：**
///
/// * `m == grid.length`
/// * `n == grid[i].length`
/// * `1 <= m, n <= 300`
/// * `grid[i][j]` 的值为 `'0'` 或 `'1'`
public struct LT0200NumberOfIslands: LeetCodeTask {
    public let id = "0200"
    public let title = "岛屿数量"
    public let url = URL(string: "https://leetcode.cn/problems/number-of-islands/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}
    
    public func run() {
        print(numIslands([["1","1","1","1","0"],["1","1","0","1","0"],["1","1","0","0","0"],["0","0","0","0","0"]]))
        print(numIslands([["1","1","0","0","0"],["1","1","0","0","0"],["0","0","1","0","0"],["0","0","0","1","1"]]))
    }

    func numIslands(_ grid: [[Character]]) -> Int {
        let rows = grid.count
        let cols = grid[0].count
        var grid = grid
        var result = 0
        
        func dfs(_ row: Int, _ col: Int) {
            guard row >= 0, col >= 0, row < rows, col < cols else {
                return
            }
            
            guard grid[row][col] == "1" else {
                return
            }
            
            grid[row][col] = "0"
            
            dfs(row + 1, col)
            dfs(row, col + 1)
            dfs(row - 1, col)
            dfs(row, col - 1)
        }
        
        for row in 0..<rows {
            for col in 0..<cols {
                if grid[row][col] == "1" {
                    dfs(row, col)
                    result += 1
                }
            }
        }
        
        return result
    }
}
