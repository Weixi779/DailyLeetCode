import Foundation

/// # LeetCode 224. Basic Calculator
/// ## 基本计算器
///
/// - 难度: 困难
/// - 链接: https://leetcode.cn/problems/basic-calculator/
///
/// ## 描述
/// 给你一个字符串表达式 `s` ，请你实现一个基本计算器来计算并返回它的值。
///
/// 注意:不允许使用任何将字符串作为数学表达式计算的内置函数，比如 `eval()` 。
///
/// **示例 1：**
///
/// ```
///
/// 输入：s = "1 + 1"
/// 输出：2
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：s = " 2-1 + 2 "
/// 输出：3
/// ```
///
/// **示例 3：**
///
/// ```
///
/// 输入：s = "(1+(4+5+2)-3)+(6+8)"
/// 输出：23
/// ```
///
/// **提示：**
///
/// * `1 <= s.length <= 3 * 10<sup>5</sup>`
/// * `s` 由数字、`'+'`、`'-'`、`'('`、`')'`、和 `' '` 组成
/// * `s` 表示一个有效的表达式
/// * `'+'` 不能用作一元运算(例如， `"+1"` 和 `"+(2 + 3)"` 无效)
/// * `'-'` 可以用作一元运算(即 `"-1"` 和 `"-(2 + 3)"` 是有效的)
/// * 输入中不存在两个连续的操作符
/// * 每个数字和运行的计算将适合于一个有符号的 32位 整数
public struct LT0224BasicCalculator: LeetCodeTask {
    public let id = "0224"
    public let title = "基本计算器"
    public let url = URL(string: "https://leetcode.cn/problems/basic-calculator/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = true

    public init() {}
    
    public func run() {
        print(calculate("1 + 1"))
    }

    func calculate(_ s: String) -> Int {
        var result: Int = 0
        var number: Int = 0
        var sign: Int = 1
        var stack: [Int] = []
        
        for char in Array(s) {
            if let value = char.wholeNumberValue {
                number = number * 10 + value
            } else if char == "+" {
                result += sign * number
                number = 0
                sign = 1
            } else if char == "-" {
                result += sign * number
                number = 0
                sign = -1
            } else if char == "(" {
                stack.append(result)
                stack.append(sign)
                result = 0
                sign = 1
            } else if char == ")" {
                result += sign * number
                number = 0
                let prevSign = stack.removeLast()
                let prevNumber = stack.removeLast()
                result = prevNumber + prevSign * result
            }
        }
        
        result += sign * number
        
        return result
    }
    
    func calculateDoubleStackVersion(_ s: String) -> Int {
        // 存放所有的数字 为了防止第一个数为负数 先往 nums 加个 0
        var nums: [Int] = [0]
        // 存放所有的操作，包括 +/-
        var ops: [Character] = []
        
        let chars = [Character](s).filter { $0 != " " }
        
        var i = 0
        
        while i < chars.count {
            let char = chars[i]
            
            if char == "(" {
                ops.append(char)
                i += 1
                continue
            }
            
            if char == ")" {
                while let last = ops.last, last != "(" {
                    calc(&nums, &ops)
                }
                if ops.last == "(" { ops.removeLast() }
                i += 1
                continue
            }
            
            if char.isWholeNumber {
                var total = 0
                while i < chars.count, let value = chars[i].wholeNumberValue {
                    total = total * 10 + value
                    i += 1
                }
                nums.append(total)
                continue
            }
            
            if isUnarySign(index: i, chars: chars) {
                nums.append(0)
            }
            
            while let last = ops.last, last != "(" {
                calc(&nums, &ops)
            }
            
            ops.append(char)
            i += 1
        }
        
        while !ops.isEmpty {
            calc(&nums, &ops)
        }
        
        return nums.last ?? 0
    }
    
    private func calc(_ nums: inout [Int], _ ops: inout [Character]) {
        guard nums.count > 1 else { return }
        guard ops.count > 0 else { return }
        let last1 = nums.removeLast()
        let last2 = nums.removeLast()
        let op = ops.removeLast()
        nums.append(op == "+" ? last2 + last1 : last2 - last1)
    }
    
    private func isUnarySign(index: Int, chars: [Character]) -> Bool {
        if index == 0 { return true }
        let prev = chars[index - 1]
        return prev == "(" || prev == "+" || prev == "-"
    }
    
    func test(s: String) -> Int {
        var result = 0
        var number = 0
        var sign = 1
        var stack = [Int]()
        
        for char in [Character](s) {
            if let value = char.wholeNumberValue {
                number = number * 10 + value
            } else if char == "+" {
                result += sign * number
                sign = 1
                number = 0
            } else if char == "-" {
                result += sign * number
                sign = -1
                number = 0
            } else if char == "(" {
                stack.append(result)
                stack.append(sign)
                result = 0
                sign = 1
            } else if char == ")" {
                result += sign * number
                number = 0
                let prevSign = stack.removeLast()
                let prevNumber = stack.removeLast()
                result = prevNumber + prevSign * result
            }
        }
        
        result += sign * number
        
        return result
    }
    
    func calculateTemplate(_ s: String) -> Int {
        var nums: [Int] = []
        var ops: [Character] = []
        let chars = Array(s).filter { $0 != " " }
        var i = 0

        func precedence(_ op: Character) -> Int {
            switch op {
            case "+", "-": return 1
            case "*", "/": return 2
            default: return -1
            }
        }

        func applyTop() {
            let b = nums.removeLast()
            let a = nums.removeLast()
            let op = ops.removeLast()
            switch op {
            case "+": nums.append(a + b)
            case "-": nums.append(a - b)
            case "*": nums.append(a * b)
            case "/": nums.append(a / b)   // Swift Int: toward zero
            default: break
            }
        }

        func isUnaryMinus(_ index: Int) -> Bool {
            if chars[index] != "-" { return false }
            if index == 0 { return true }
            let prev = chars[index - 1]
            return prev == "(" || prev == "+" || prev == "-" || prev == "*" || prev == "/"
        }

        while i < chars.count {
            let ch = chars[i]
            
            if ch.isWholeNumber {
                var total = 0
                while i < chars.count, let value = chars[i].wholeNumberValue {
                    total = total * 10 + value
                    i += 1
                }
                nums.append(total)
                continue
            }
            
            if ch == "(" {
                ops.append(ch)
                i += 1
                continue
            }
            
            if ch == ")" {
                while let top = ops.last, top != "(" {
                    applyTop()
                }
                _ = ops.removeLast() // pop '('
                i += 1
                continue
            }
            
            // 处理一元负号，如 -1、(-2)、3*-4
            if isUnaryMinus(i) {
                nums.append(0)
            }
            
            // 当前是 + - * /
            while let top = ops.last, top != "(", precedence(top) >= precedence(ch) {
                applyTop()
            }
            ops.append(ch)
            i += 1
        }
        
        while !ops.isEmpty {
            applyTop()
        }

        return nums.last ?? 0
    }

}
