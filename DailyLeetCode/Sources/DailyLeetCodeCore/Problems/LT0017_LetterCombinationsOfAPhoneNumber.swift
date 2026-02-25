import Foundation

/// # LeetCode 17. Letter Combinations of a Phone Number
/// ## 电话号码的字母组合
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/letter-combinations-of-a-phone-number/
///
/// ## 描述
/// 给定一个仅包含数字 `2-9` 的字符串，返回所有它能表示的字母组合。答案可以按 **任意顺序** 返回。
///
/// 给出数字到字母的映射如下（与电话按键相同）。注意 1 不对应任何字母。
///
/// ![](https://pic.leetcode.cn/1752723054-mfIHZs-image.png)
///
/// **示例 1：**
///
/// ```
///
/// 输入：digits = "23"
/// 输出：["ad","ae","af","bd","be","bf","cd","ce","cf"]
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：digits = "2"
/// 输出：["a","b","c"]
/// ```
///
/// **提示：**
///
/// * `1 <= digits.length <= 4`
/// * `digits[i]` 是范围 `['2', '9']` 的一个数字。
public struct LT0017LetterCombinationsOfAPhoneNumber: LeetCodeTask {
    public let id = "0017"
    public let title = "电话号码的字母组合"
    public let url = URL(string: "https://leetcode.cn/problems/letter-combinations-of-a-phone-number/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}
    
    public func run() {
        print(letterCombinations("23"))
        print(letterCombinations("2"))
    }

    func letterCombinations(_ digits: String) -> [String] {
        let digits = [Character](digits)
        let map: [Character: String] = [
            "2": "abc", "3": "def", "4": "ghi",
            "5": "jkl", "6": "mno", "7": "pqrs",
            "8": "tuv", "9": "wxyz"
        ]
        
        var result: Set<String> = .init()
        var temp: String = ""
        
        func dfs(_ index: Int) {
            guard index != digits.count else {
                result.insert(temp)
                return
            }
            
            for char in map[digits[index]]! {
                temp.append(char)
                dfs(index + 1)
                temp.removeLast()
            }
        }
        
        dfs(0)
        
        return Array(result)
    }
}
