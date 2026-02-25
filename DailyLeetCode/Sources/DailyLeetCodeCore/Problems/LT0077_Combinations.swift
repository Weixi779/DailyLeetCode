import Foundation

/// # LeetCode 77. Combinations
/// ## 组合
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/combinations/
///
/// ## 描述
/// 给定两个整数 `n` 和 `k`，返回范围 `[1, n]` 中所有可能的 `k` 个数的组合。
///
/// 你可以按 **任何顺序** 返回答案。
///
/// **示例 1：**
///
/// ```
///
/// 输入：n = 4, k = 2
/// 输出：
/// [
///   [2,4],
///   [3,4],
///   [2,3],
///   [1,2],
///   [1,3],
///   [1,4],
/// ]
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：n = 1, k = 1
/// 输出：[[1]]
/// ```
///
/// **提示：**
///
/// * `1 <= n <= 20`
/// * `1 <= k <= n`
public struct LT0077Combinations: LeetCodeTask {
    public let id = "0077"
    public let title = "组合"
    public let url = URL(string: "https://leetcode.cn/problems/combinations/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}
    
    public func run() {
        print(combine(4, 2))
        print(combine(1, 1))
    }

    func combine(_ n: Int, _ k: Int) -> [[Int]] {
        var result = Set<[Int]>()
        var temp = [Int]()
        
        func dfs(_ index: Int) {
            guard temp.count != k else {
                result.insert(temp)
                return
            }
            
            guard index <= n else { return }
            
            for i in index...n {
                temp.append(i)
                dfs(i + 1)
                temp.removeLast()
            }
        }
        
        dfs(1)
        
        return Array(result)
    }
}
