import Foundation

/// # LeetCode 56. Merge Intervals
/// ## 合并区间
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/merge-intervals/
///
/// ## 描述
/// 以数组 `intervals` 表示若干个区间的集合，其中单个区间为 `intervals[i] = [start<sub>i</sub>, end<sub>i</sub>]` 。请你合并所有重叠的区间，并返回 *一个不重叠的区间数组，该数组需恰好覆盖输入中的所有区间* 。
///
/// **示例 1：**
///
/// ```
///
/// 输入：intervals = [[1,3],[2,6],[8,10],[15,18]]
/// 输出：[[1,6],[8,10],[15,18]]
/// 解释：区间 [1,3] 和 [2,6] 重叠, 将它们合并为 [1,6].
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：intervals = [[1,4],[4,5]]
/// 输出：[[1,5]]
/// 解释：区间 [1,4] 和 [4,5] 可被视为重叠区间。
/// ```
///
/// **示例 3：**
///
/// ```
///
/// 输入：intervals = [[4,7],[1,4]]
/// 输出：[[1,7]]
/// 解释：区间 [1,4] 和 [4,7] 可被视为重叠区间。
/// ```
///
/// **提示：**
///
/// * `1 <= intervals.length <= 10<sup>4</sup>`
/// * `intervals[i].length == 2`
/// * `0 <= start<sub>i</sub> <= end<sub>i</sub> <= 10<sup>4</sup>`
public struct LT0056MergeIntervals: LeetCodeTask {
    public let id = "0056"
    public let title = "合并区间"
    public let url = URL(string: "https://leetcode.cn/problems/merge-intervals/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func merge(_ intervals: [[Int]]) -> [[Int]] {
        let intervals = intervals.sorted(by: { $0[0] < $1[0] })
        var result = [[Int]]()
    
        for interval in intervals {
            if let last = result.last, interval[0] <= last[1] {
                result.removeLast()
                result.append([last[0], max(interval[1], last[1])])
            } else {
                result.append(interval)
            }
        }
        
        return result
    }
}
