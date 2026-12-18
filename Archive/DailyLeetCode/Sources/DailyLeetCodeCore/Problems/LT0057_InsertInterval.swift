import Foundation

/// # LeetCode 57. Insert Interval
/// ## 插入区间
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/insert-interval/
///
/// ## 描述
/// 给你一个 **无重叠的** *，*按照区间起始端点排序的区间列表 `intervals`，其中 `intervals[i] = [start<sub>i</sub>, end<sub>i</sub>]` 表示第 `i` 个区间的开始和结束，并且 `intervals` 按照 `start<sub>i</sub>` 升序排列。同样给定一个区间 `newInterval = [start, end]` 表示另一个区间的开始和结束。
///
/// 在 `intervals` 中插入区间 `newInterval`，使得 `intervals` 依然按照 `start<sub>i</sub>` 升序排列，且区间之间不重叠（如果有必要的话，可以合并区间）。
///
/// 返回插入之后的 `intervals`。
///
/// **注意** 你不需要原地修改 `intervals`。你可以创建一个新数组然后返回它。
///
/// **示例 1：**
///
/// ```
///
/// 输入：intervals = [[1,3],[6,9]], newInterval = [2,5]
/// 输出：[[1,5],[6,9]]
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：intervals = [[1,2],[3,5],[6,7],[8,10],[12,16]], newInterval = [4,8]
/// 输出：[[1,2],[3,10],[12,16]]
/// 解释：这是因为新的区间 [4,8] 与 [3,5],[6,7],[8,10] 重叠。
/// ```
///
/// **提示：**
///
/// * `0 <= intervals.length <= 10<sup>4</sup>`
/// * `intervals[i].length == 2`
/// * `0 <= start<sub>i</sub> <= end<sub>i</sub> <= 10<sup>5</sup>`
/// * `intervals` 根据 `start<sub>i</sub>` 按 **升序** 排列
/// * `newInterval.length == 2`
/// * `0 <= start <= end <= 10<sup>5</sup>`
public struct LT0057InsertInterval: LeetCodeTask {
    public let id = "0057"
    public let title = "插入区间"
    public let url = URL(string: "https://leetcode.cn/problems/insert-interval/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func insert(_ intervals: [[Int]], _ newInterval: [Int]) -> [[Int]] {
        var leftIntervals = [[Int]]()
        var rightIntervals = [[Int]]()
        var tempIntervals = [[Int]]()
        
        for interval in intervals {
            if interval[1] < newInterval[0] {
                leftIntervals.append(interval)
            } else if interval[0] > newInterval[1] {
                rightIntervals.append(interval)
            } else {
                tempIntervals.append(interval)
            }
        }
        
        tempIntervals.append(newInterval)
     
        var merged = tempIntervals[0]
        for i in 1..<tempIntervals.count {
            merged[0] = min(merged[0], tempIntervals[i][0])
            merged[1] = max(merged[1], tempIntervals[i][1])
        }

        return leftIntervals + [merged] + rightIntervals
    }
}
