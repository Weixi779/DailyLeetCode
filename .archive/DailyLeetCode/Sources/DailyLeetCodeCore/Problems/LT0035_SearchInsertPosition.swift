import Foundation

/// # LeetCode 35. Search Insert Position
/// ## 搜索插入位置
///
/// - 难度: 简单
/// - 链接: https://leetcode.cn/problems/search-insert-position/
///
/// ## 描述
/// 给定一个排序数组和一个目标值，在数组中找到目标值，并返回其索引。如果目标值不存在于数组中，返回它将会被按顺序插入的位置。
///
/// 请必须使用时间复杂度为 `O(log n)` 的算法。
///
/// **示例 1:**
///
/// ```
///
/// 输入: nums = [1,3,5,6], target = 5
/// 输出: 2
/// ```
///
/// **示例 2:**
///
/// ```
///
/// 输入: nums = [1,3,5,6], target = 2
/// 输出: 1
/// ```
///
/// **示例 3:**
///
/// ```
///
/// 输入: nums = [1,3,5,6], target = 7
/// 输出: 4
/// ```
///
/// **提示:**
///
/// * `1 <= nums.length <= 10<sup>4</sup>`
/// * `-10<sup>4</sup> <= nums[i] <= 10<sup>4</sup>`
/// * `nums` 为 **无重复元素** 的 **升序** 排列数组
/// * `-10<sup>4</sup> <= target <= 10<sup>4</sup>`
public struct LT0035SearchInsertPosition: LeetCodeTask {
    public let id = "0035"
    public let title = "搜索插入位置"
    public let url = URL(string: "https://leetcode.cn/problems/search-insert-position/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}
    
    public func run() {
        print(searchInsert([1,3,5,6], 5))
        print(searchInsert([1,3,5,6], 2))
        print(searchInsert([1,3,5,6], 7))
    }

    func searchInsert(_ nums: [Int], _ target: Int) -> Int {
        var left = 0
        var right = nums.count

        while left < right {
            let mid = left + (right - left) / 2
            if nums[mid] < target {
                left = mid + 1
            } else {
                right = mid
            }
        }

        return left
    }
    
    func searchInsertOtherVersion(_ nums: [Int], _ target: Int) -> Int {
        var left = 0
        var right = nums.count - 1

        while left <= right {
            let mid = left + (right - left) / 2
            if nums[mid] == target {
                return mid
            } else if nums[mid] < target {
                left = mid + 1
            } else {
                right = mid - 1
            }
        }

        return left
    }
}
