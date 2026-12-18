import Foundation

/// # LeetCode 74. Search a 2D Matrix
/// ## 搜索二维矩阵
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/search-a-2d-matrix/
///
/// ## 描述
/// 给你一个满足下述两条属性的 `m x n` 整数矩阵：
///
/// * 每行中的整数从左到右按非严格递增顺序排列。
/// * 每行的第一个整数大于前一行的最后一个整数。
///
/// 给你一个整数 `target` ，如果 `target` 在矩阵中，返回 `true` ；否则，返回 `false` 。
///
/// **示例 1：**
/// ![](https://assets.leetcode.com/uploads/2020/10/05/mat.jpg)
///
/// ```
///
/// 输入：matrix = [[1,3,5,7],[10,11,16,20],[23,30,34,60]], target = 3
/// 输出：true
/// ```
///
/// **示例 2：**
/// ![](https://assets.leetcode.cn/aliyun-lc-upload/uploads/2020/11/25/mat2.jpg)
///
/// ```
///
/// 输入：matrix = [[1,3,5,7],[10,11,16,20],[23,30,34,60]], target = 13
/// 输出：false
/// ```
///
/// **提示：**
///
/// * `m == matrix.length`
/// * `n == matrix[i].length`
/// * `1 <= m, n <= 100`
/// * `-10<sup>4</sup> <= matrix[i][j], target <= 10<sup>4</sup>`
public struct LT0074SearchA2DMatrix: LeetCodeTask {
    public let id = "0074"
    public let title = "搜索二维矩阵"
    public let url = URL(string: "https://leetcode.cn/problems/search-a-2d-matrix/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func searchMatrix(_ matrix: [[Int]], _ target: Int) -> Bool {
        let rows = matrix.count
        let cols = matrix[0].count
        var row = 0
        var col = cols - 1
        
        while row < rows, col >= 0 {
            let current = matrix[row][col]
            if matrix[row][col] == target {
                return true
            }
            
            if current > target {
                col -= 1
            } else {
                row += 1
            }
        }
        
        return false
    }
}
