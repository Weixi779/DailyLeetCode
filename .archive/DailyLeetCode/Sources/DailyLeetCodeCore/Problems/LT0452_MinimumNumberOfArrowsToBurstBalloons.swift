import Foundation

/// # LeetCode 452. Minimum Number of Arrows to Burst Balloons
/// ## 用最少数量的箭引爆气球
///
/// - 难度: 中等
/// - 链接: https://leetcode.cn/problems/minimum-number-of-arrows-to-burst-balloons/
///
/// ## 描述
/// 有一些球形气球贴在一堵用 XY 平面表示的墙面上。墙面上的气球记录在整数数组 `points` ，其中`points[i] = [x<sub>start</sub>, x<sub>end</sub>]` 表示水平直径在 `x<sub>start</sub>` 和 `x<sub>end</sub>`之间的气球。你不知道气球的确切 y 坐标。
///
/// 一支弓箭可以沿着 x 轴从不同点 **完全垂直** 地射出。在坐标 `x` 处射出一支箭，若有一个气球的直径的开始和结束坐标为 `x<sub>start</sub>`<sub>，</sub>`x<sub>end</sub>`<sub>，</sub> 且满足 `x<sub>start</sub> ≤ x ≤ x<sub>end</sub>`<sub>，</sub>则该气球会被 **引爆** <sub>。</sub>可以射出的弓箭的数量 **没有限制** 。 弓箭一旦被射出之后，可以无限地前进。
///
/// 给你一个数组 `points` ，*返回引爆所有气球所必须射出的 **最小** 弓箭数* 。
///
/// **示例 1：**
///
/// ```
///
/// 输入：points = [[10,16],[2,8],[1,6],[7,12]]
/// 输出：2
/// 解释：气球可以用2支箭来爆破:
/// -在x = 6处射出箭，击破气球[2,8]和[1,6]。
/// -在x = 11处发射箭，击破气球[10,16]和[7,12]。
/// ```
///
/// **示例 2：**
///
/// ```
///
/// 输入：points = [[1,2],[3,4],[5,6],[7,8]]
/// 输出：4
/// 解释：每个气球需要射出一支箭，总共需要4支箭。
/// ```
///
/// **示例 3：**
///
/// ```
///
/// 输入：points = [[1,2],[2,3],[3,4],[4,5]]
/// 输出：2
/// 解释：气球可以用2支箭来爆破:
/// - 在x = 2处发射箭，击破气球[1,2]和[2,3]。
/// - 在x = 4处射出箭，击破气球[3,4]和[4,5]。
/// ```
///
/// **提示:**
///
/// * `1 <= points.length <= 10<sup>5</sup>`
/// * `points[i].length == 2`
/// * `-2<sup>31</sup> <= x<sub>start</sub> < x<sub>end</sub> <= 2<sup>31</sup> - 1`
public struct LT0452MinimumNumberOfArrowsToBurstBalloons: LeetCodeTask {
    public let id = "0452"
    public let title = "用最少数量的箭引爆气球"
    public let url = URL(string: "https://leetcode.cn/problems/minimum-number-of-arrows-to-burst-balloons/")!
    public let tags: [ProblemTag] = []
    public let isEnabled = false

    public init() {}

    func findMinArrowShots(_ points: [[Int]]) -> Int {
        var result = 0
        let points = points.sorted {
            return $0[0] < $1[0]
        }
        
        var minNumber = Int.min
        
        for point in points {
            if point[0] > minNumber {
                result += 1
                minNumber = point[1]
            } else {
                minNumber = min(minNumber, point[1])
            }
        }
        
        return result
    }
    
    public func run() {
        print(findMinArrowShots([[10,16],[2,8],[1,6],[7,12]]))
        print(findMinArrowShots([[1,2],[3,4],[5,6],[7,8]]))
        print(findMinArrowShots([[1,2],[2,3],[3,4],[4,5]]))
        print(findMinArrowShots([[1,10], [2,3], [4,5]]))
    }
}
