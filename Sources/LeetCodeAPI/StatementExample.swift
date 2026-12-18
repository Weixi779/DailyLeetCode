//
//  StatementExample.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation

struct StatementExample {
    let inputs: [String]
    let output: String?

    init?(_ block: String) {
        let text = block.trimmingCharacters(in: .whitespacesAndNewlines)
        let outputs = text.matches(of: /(?i)\n[ \t]*(?:输出|Output)[ \t]*(?:[:：]|\n)\s*/)
        guard let input = text.prefixMatch(of: /(?i)^(?:输入|Input)[ \t]*(?:[:：]|\n)\s*/),
              outputs.count == 1, let output = outputs.first,
              input.range.upperBound < output.range.lowerBound
        else { return nil }

        let raw = text[input.range.upperBound..<output.range.lowerBound]
        let arguments = Self.arguments(raw)
        guard !arguments.isEmpty, arguments.allSatisfy(Self.isValue) else { return nil }
        inputs = arguments.map(Self.normalized)
        let result = text[output.range.upperBound...].prefix { !$0.isNewline }
            .trimmingCharacters(in: .whitespacesAndNewlines)
        // Explanations, incomplete values and prose are unsafe to turn into assertions.
        self.output = Self.isValue(result) ? result : nil
    }

    static func isValue(_ value: String) -> Bool {
        (try? JSONSerialization.jsonObject(with: Data(value.utf8), options: .fragmentsAllowed)) != nil
    }

    /// Ignore formatting outside literals, including spaces after array separators.
    static func normalized(_ value: String) -> String {
        value.matches(of: /"(?:\\.|[^"\\])*"|\S/).map { $0.output }.joined()
    }

    /// Split only between parameters. Design problems place two arrays on separate lines.
    private static func arguments(_ input: Substring) -> [String] {
        var arguments: [String] = []
        var depth = 0
        var start = input.startIndex
        func append(until end: String.Index) {
            let argument = input[start..<end].trimmingCharacters(in: .whitespacesAndNewlines)
            if !argument.isEmpty {
                let value = argument.replacing(/^[A-Za-z_]\w*\s*=\s*/, with: "")
                arguments.append(value)
            }
        }
        for match in input.matches(of: /"(?:\\.|[^"\\])*"|[\[\]{},，\n]/) {
            switch match.output {
            case "[", "{": depth += 1
            case "]", "}": depth -= 1
            case ",", "，", "\n":
                if depth == 0 {
                    append(until: match.range.lowerBound)
                    start = match.range.upperBound
                }
            default: break
            }
        }
        append(until: input.endIndex)
        return arguments
    }
}
