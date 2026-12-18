import Foundation

/// # LeetCode 228. Summary Ranges
/// ## 汇总区间
///
/// - 难度: 简单
/// - 链接: https://leetcode.cn/problems/summary-ranges/
///
/// ## 描述
/// 给定一个 **无重复元素** 的 **有序** 整数数组 `nums` 。
///
/// 区间 `[a,b]` 是从 `a` 到 `b`（包含）的所有整数的集合。
///
/// 返回 ***恰好覆盖数组中所有数字** 的 **最小有序** 区间范围列表* 。也就是说，`nums` 的每个元素都恰好被某个区间范围所覆盖，并且不存在属于某个区间但不属于 `nums` 的数字 `x` 。
///
/// 列表中的每个区间范围 `[a,b]` 应该按如下格式输出：
///
/// * `"a->b"` ，如果 `a != b`
/// * `"a"` ，如果 `a == b`
///
/// **示例 1：**
///
/// ```
///
/// 输入：nums = [0,1,2,4,5,7]
/// 输出：["0->2","4->5","7"]
/// 解释：区间范围是：
/// [0,2] --> "0->2"
/// [4,5] --> "4->5"
/// [7,7] --> "7"
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：nums = [0,2,3,4,6,8,9]
/// 输出：["0","2->4","6","8->9"]
/// 解释：区间范围是：
/// [0,0] --> "0"
/// [2,4] --> "2->4"
/// [6,6] --> "6"
/// [8,9] --> "8->9"
/// ```
///
/// **提示：**
///
/// * `0 <= nums.length <= 20`
/// * `-2<sup>31</sup> <= nums[i] <= 2<sup>31</sup> - 1`
/// * `nums` 中的所有值都 **互不相同**
/// * `nums` 按升序排列
public struct LT0228SummaryRanges: LeetCodeTask {
    public let id = "0228"
    public let title = "汇总区间"
    public let url = URL(string: "https://leetcode.cn/problems/summary-ranges/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}
    
    public func run() {
        print(summaryRanges([0,1,2,4,5,7]))
        print(summaryRanges([0,2,3,4,6,8,9]))
    }

    func summaryRanges(_ nums: [Int]) -> [String] {
        var result = [String]()
        var start = nums[0]
        var prev = nums[0]
        
        for i in 1..<nums.count {
            if nums[i] == prev + 1 {
                prev = nums[i]
            } else {
                result.append(start == prev ? "\(start)" : "\(start)->\(prev)")
                start = nums[i]
                prev = nums[i]
            }
        }
        
        result.append(start == prev ? "\(start)" : "\(start)->\(prev)")
        
        return result
    }
}
