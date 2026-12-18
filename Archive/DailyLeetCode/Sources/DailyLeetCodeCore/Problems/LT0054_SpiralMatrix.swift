import Foundation

/// # LeetCode 54. Spiral Matrix
/// ## 螺旋矩阵
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/spiral-matrix/
///
/// ## 描述
/// 给你一个 `m` 行 `n` 列的矩阵 `matrix` ，请按照 **顺时针螺旋顺序** ，返回矩阵中的所有元素。
///
/// **示例 1：**
/// ![](https://assets.leetcode.com/uploads/2020/11/13/spiral1.jpg)
///
/// ```
///
/// 输入：matrix = [[1,2,3],[4,5,6],[7,8,9]]
/// 输出：[1,2,3,6,9,8,7,4,5]
/// ```
///
/// **示例 2：**
/// ![](https://assets.leetcode.com/uploads/2020/11/13/spiral.jpg)
///
/// ```
///
/// 输入：matrix = [[1,2,3,4],[5,6,7,8],[9,10,11,12]]
/// 输出：[1,2,3,4,8,12,11,10,9,5,6,7]
/// ```
///
/// **提示：**
///
/// * `m == matrix.length`
/// * `n == matrix[i].length`
/// * `1 <= m, n <= 10`
/// * `-100 <= matrix[i][j] <= 100`
public struct LT0054SpiralMatrix: LeetCodeTask {
    public let id = "0054"
    public let title = "螺旋矩阵"
    public let url = URL(string: "https://leetcode.cn/problems/spiral-matrix/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}
    
    public func run() {
        print(spiralOrder([[1,2,3],[4,5,6],[7,8,9]]))
        print(spiralOrder([[1,2,3,4],[5,6,7,8],[9,10,11,12]]))
        
    }

    func spiralOrder(_ matrix: [[Int]]) -> [Int] {
        var result = [Int]()
        var visited = [[Bool]](repeating: [Bool](repeating: false, count: matrix[0].count), count: matrix.count)
        var row = 0, col = 0
        let rows = matrix.count, cols = matrix[0].count
        let directions = [(0, 1), (1, 0), (0, -1), (-1, 0)]
        var directionIndex = 0
        
        for _ in 0..<(rows * cols) {
            result.append(matrix[row][col])
            visited[row][col] = true
            
            var nextRow = row + directions[directionIndex].0
            var nextCol = col + directions[directionIndex].1

            if !(nextRow >= 0 && nextCol >= 0 &&
                 nextRow < rows && nextCol < cols &&
                 !visited[nextRow][nextCol]) {
                directionIndex = (directionIndex + 1) % 4
                nextRow = row + directions[directionIndex].0
                nextCol = col + directions[directionIndex].1
            }

            row = nextRow
            col = nextCol
        }
        
        return result
    }
}
