import Foundation

/// # LeetCode 146. LRU Cache
/// ## LRU 缓存
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/lru-cache/
///
/// ## 描述
/// 请你设计并实现一个满足 [LRU (最近最少使用) 缓存](https://baike.baidu.com/item/LRU) 约束的数据结构。
///
/// 实现 `LRUCache` 类：
///
/// * `LRUCache(int capacity)` 以 **正整数** 作为容量 `capacity` 初始化 LRU 缓存
/// * `int get(int key)` 如果关键字 `key` 存在于缓存中，则返回关键字的值，否则返回 `-1` 。
/// * `void put(int key, int value)` 如果关键字 `key` 已经存在，则变更其数据值 `value` ；如果不存在，则向缓存中插入该组 `key-value` 。如果插入操作导致关键字数量超过 `capacity` ，则应该 **逐出** 最久未使用的关键字。
///
/// 函数 `get` 和 `put` 必须以 `O(1)` 的平均时间复杂度运行。
///
/// **示例：**
///
/// ```
///
/// 输入
/// ["LRUCache", "put", "put", "get", "put", "get", "put", "get", "get", "get"]
/// [[2], [1, 1], [2, 2], [1], [3, 3], [2], [4, 4], [1], [3], [4]]
/// 输出
/// [null, null, null, 1, null, -1, null, -1, 3, 4]
///
/// 解释
/// LRUCache lRUCache = new LRUCache(2);
/// lRUCache.put(1, 1); // 缓存是 {1=1}
/// lRUCache.put(2, 2); // 缓存是 {1=1, 2=2}
/// lRUCache.get(1);    // 返回 1
/// lRUCache.put(3, 3); // 该操作会使得关键字 2 作废，缓存是 {1=1, 3=3}
/// lRUCache.get(2);    // 返回 -1 (未找到)
/// lRUCache.put(4, 4); // 该操作会使得关键字 1 作废，缓存是 {4=4, 3=3}
/// lRUCache.get(1);    // 返回 -1 (未找到)
/// lRUCache.get(3);    // 返回 3
/// lRUCache.get(4);    // 返回 4
/// ```
///
/// **提示：**
///
/// * `1 <= capacity <= 3000`
/// * `0 <= key <= 10000`
/// * `0 <= value <= 10<sup>5</sup>`
/// * 最多调用 `2 * 10<sup>5</sup>` 次 `get` 和 `put`
public struct LT0146LruCache: LeetCodeTask {
    public let id = "0146"
    public let title = "LRU 缓存"
    public let url = URL(string: "https://leetcode.cn/problems/lru-cache/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    class LRUCache {
        
        final class DoubleNode {
            let key: Int
            var value: Int
            var prev: DoubleNode?
            var next: DoubleNode?
            
            init(_ key: Int, _ value: Int) {
                self.key = key
                self.value = value
                self.prev = nil
                self.next = nil
            }
        }
        
        let maxCount: Int
        var map: [Int: DoubleNode]
        var head: DoubleNode
        var tail: DoubleNode

        init(_ capacity: Int) {
            self.maxCount = capacity
            self.map = .init()
            self.head = .init(-1, -1)
            self.tail = .init(-1, -1)
            self.head.next = tail
            self.tail.prev = head
        }
        
        func get(_ key: Int) -> Int {
            guard let node = map[key] else {
                return -1
            }
            
            removeNode(node)
            addToHead(node)
            return node.value
        }
        
        func put(_ key: Int, _ value: Int) {
            if let node = map[key] {
                node.value = value
                removeNode(node)
                addToHead(node)
                return
            }
            
            if map.count == maxCount, let tailNode = removeTail() {
                map.removeValue(forKey: tailNode.key)
            }
            
            let newNode = DoubleNode(key, value)
            map[key] = newNode
            addToHead(newNode)
        }
        
        private func addToHead(_ node: DoubleNode?) {
            node?.prev = head
            node?.next = head.next
            head.prev?.next = node
            head.next = node
        }
        
        private func removeNode(_ node: DoubleNode?) {
            node?.prev?.next = node?.next
            node?.next?.prev = node?.prev
        }
        
        private func removeTail() -> DoubleNode? {
            guard let node = tail.prev, node !== head else {
                return nil
            }
            
            removeNode(node)
            return node
        }
    }
}
