import Foundation

/// # LeetCode 102. Binary Tree Level Order Traversal
/// ## 二叉树的层序遍历
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/binary-tree-level-order-traversal/
///
/// ## 描述
/// 给你二叉树的根节点 `root` ，返回其节点值的 **层序遍历** 。 （即逐层地，从左到右访问所有节点）。
///
/// **示例 1：**
/// ![](https://assets.leetcode.com/uploads/2021/02/19/tree1.jpg)
///
/// ```
///
/// 输入：root = [3,9,20,null,null,15,7]
/// 输出：[[3],[9,20],[15,7]]
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：root = [1]
/// 输出：[[1]]
/// ```
///
/// **示例 3：**
///
/// ```
///
/// 输入：root = []
/// 输出：[]
/// ```
///
/// **提示：**
///
/// * 树中节点数目在范围 `[0, 2000]` 内
/// * `-1000 <= Node.val <= 1000`
public struct LT0102BinaryTreeLevelOrderTraversal: LeetCodeTask {
    public let id = "0102"
    public let title = "二叉树的层序遍历"
    public let url = URL(string: "https://leetcode.cn/problems/binary-tree-level-order-traversal/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func levelOrder(_ root: TreeNode?) -> [[Int]] {
        guard let root = root else { return [] }
        
        var result = [[Int]]()
        var nodes: [TreeNode] = [root]
        
        while !nodes.isEmpty {
            var nextNodes = [TreeNode]()
            var tempValue = [Int]()
            
            for node in nodes {
                tempValue.append(node.val)
                
                if let left = node.left {
                    nextNodes.append(left)
                }
                
                if let right = node.right {
                    nextNodes.append(right)
                }
            }
            
            result.append(tempValue)
            nodes = nextNodes
        }
        
        return result
    }
}
