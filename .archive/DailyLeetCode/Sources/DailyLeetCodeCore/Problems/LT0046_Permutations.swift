import Foundation

/// # LeetCode 46. Permutations
/// ## 全排列
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/permutations/
///
/// ## 描述
/// 给定一个不含重复数字的数组 `nums` ，返回其 *所有可能的全排列* 。你可以 **按任意顺序** 返回答案。
///
/// **示例 1：**
///
/// ```
///
/// 输入：nums = [1,2,3]
/// 输出：[[1,2,3],[1,3,2],[2,1,3],[2,3,1],[3,1,2],[3,2,1]]
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：nums = [0,1]
/// 输出：[[0,1],[1,0]]
/// ```
///
/// **示例 3：**
///
/// ```
///
/// 输入：nums = [1]
/// 输出：[[1]]
/// ```
///
/// **提示：**
///
/// * `1 <= nums.length <= 6`
/// * `-10 <= nums[i] <= 10`
/// * `nums` 中的所有整数 **互不相同**
public struct LT0046Permutations: LeetCodeTask {
    public let id = "0046"
    public let title = "全排列"
    public let url = URL(string: "https://leetcode.cn/problems/permutations/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}
    
    public func run() {
        print(permute([1,2,3]))
        print(permute([0,1]))
    }

    func permute(_ nums: [Int]) -> [[Int]] {
        var result = Set<[Int]>()
        var temp = [Int]()
        
        func dfs(_ index: Int) {
            guard index != nums.count else {
                result.insert(temp)
                return
            }
            
            for num in nums where !temp.contains(num) {
                temp.append(num)
                dfs(index + 1)
                temp.removeLast()
            }
        }
        
        dfs(0)
        
        return Array(result)
    }
}
