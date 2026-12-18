import Foundation

/// # LeetCode 104. Maximum Depth of Binary Tree
/// ## 二叉树的最大深度
///
/// - 难度: 简单
/// - 链接: https://leetcode.cn/problems/maximum-depth-of-binary-tree/
///
/// ## 描述
/// 给定一个二叉树 `root` ，返回其最大深度。
///
/// 二叉树的 **最大深度** 是指从根节点到最远叶子节点的最长路径上的节点数。
///
/// **示例 1：**
///
/// ![](https://assets.leetcode.com/uploads/2020/11/26/tmp-tree.jpg)
///
/// ```
///
/// 输入：root = [3,9,20,null,null,15,7]
/// 输出：3
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：root = [1,null,2]
/// 输出：2
/// ```
///
/// **提示：**
///
/// * 树中节点的数量在 `[0, 10<sup>4</sup>]` 区间内。
/// * `-100 <= Node.val <= 100`
public struct LT0104MaximumDepthOfBinaryTree: LeetCodeTask {
    public let id = "0104"
    public let title = "二叉树的最大深度"
    public let url = URL(string: "https://leetcode.cn/problems/maximum-depth-of-binary-tree/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    /// DFS Version
    func maxDepth(_ root: TreeNode?) -> Int {
        guard let node = root else { return 0 }
        
        return max(maxDepth(node.left), maxDepth(node.right)) + 1
    }
    
    /// BFS Version
    func maxDepthII(_ root: TreeNode?) -> Int {
        guard let node = root else { return 0 }

        var result = 0
        var nodes = [node]
        
        while !nodes.isEmpty {
            var tempNodes = [TreeNode]()
            
            for node in nodes {
                if let left = node.left {
                    tempNodes.append(left)
                }
                
                if let right = node.right {
                    tempNodes.append(right)
                }
            }
            
            result += 1
            nodes = tempNodes
        }
        
        return result
    }
}
