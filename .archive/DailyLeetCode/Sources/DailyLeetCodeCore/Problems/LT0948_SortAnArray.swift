import Foundation

/// # LeetCode 948. Sort an Array
/// ## 排序数组
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/sort-an-array/
///
/// ## 描述
/// 给你一个整数数组 `nums`，请你将该数组升序排列。
///
/// 你必须在 **不使用任何内置函数** 的情况下解决问题，时间复杂度为 `O(nlog(n))`，并且空间复杂度尽可能小。
///
/// **示例 1：**
///
/// ```
///
/// 输入：nums = [5,2,3,1]
/// 输出：[1,2,3,5]
/// 解释：数组排序后，某些数字的位置没有改变（例如，2 和 3），而其他数字的位置发生了改变（例如，1 和 5）。
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：nums = [5,1,1,2,0,0]
/// 输出：[0,0,1,1,2,5]
/// 解释：请注意，nums 的值不一定唯一。
/// ```
///
/// **提示：**
///
/// * `1 <= nums.length <= 5 * 10<sup>4</sup>`
/// * `-5 * 10<sup>4</sup> <= nums[i] <= 5 * 10<sup>4</sup>`
public struct LT0948SortAnArray: LeetCodeTask {
    public let id = "0948"
    public let title = "排序数组"
    public let url = URL(string: "https://leetcode.cn/problems/sort-an-array/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func sortArray(_ nums: [Int]) -> [Int] {
        var nums = nums
        quickSort(&nums, 0, nums.count - 1)
        return nums
    }
    
    private func quickSort(_ nums: inout [Int], _ left: Int, _ right: Int) {
        guard left < right else { return }
        let pivotIndex = partition(&nums, left, right)
        quickSort(&nums, left, pivotIndex - 1)
        quickSort(&nums, pivotIndex + 1, right)
    }
    
    private func partition(_ nums: inout [Int], _ left: Int, _ right: Int) -> Int {
        let pivot = nums[right]
        
        var i = left
        
        for j in left..<right {
            if nums[j] < pivot {
                nums.swapAt(i, j)
                i += 1
            }
        }
        
        nums.swapAt(i, right)
        return i
    }
    
}
