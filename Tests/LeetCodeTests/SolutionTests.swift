//
//  SolutionTests.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import LeetCode
import Testing

@Suite
struct SolutionTests {
    private final class Counter { var count = 0 }
    private let counter = Counter()

    static func verify(_ solve: (Int) -> Int) {
        #expect(solve(1) == 2)
        #expect(solve(2) == 3)
    }

    @Solution
    func increment(value: Int) -> Int {
        counter.count += 1
        return value + counter.count
    }

    @Test func ordinaryCallsShareState() {
        let instance = SolutionTests()
        #expect(instance.increment(value: 1) == 2)
        #expect(instance.increment(value: 1) == 3)
    }
}

extension SolutionTests {
    @Suite
    struct Round2 {
        @Solution
        func increment(_ value: Int) -> Int { value + 1 }
    }
}

@Suite
struct MutationTests {
    private var calls = 0

    static func verify(_ solve: (inout [Int], Int) -> Void) {
        var values = [0]
        solve(&values, 2)
        #expect(values == [2])
        solve(&values, 3)
        #expect(values == [5])
    }

    @Solution
    mutating func increment(_ values: inout [Int], by amount: Int) {
        calls += 1
        values[0] += amount * calls
    }

    @Solution
    func alternative(_ values: inout [Int], _ amount: Int) {
        values[0] += amount
    }
}
