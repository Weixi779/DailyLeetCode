//
//  ExamplesRenderer.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation
import LeetCodeAPI

struct ExamplesRenderer {
    let source: String?
    let skipped: [Int]

    init(name: String, method: Template.Method, examples: [Example], outputIndex: Int?) {
        var snippets = [String]()
        var skipped = [Int]()
        for (index, example) in examples.enumerated() {
            if let code = Self.render(example, index: index, method: method, outputIndex: outputIndex) {
                snippets.append(code)
            } else {
                skipped.append(index + 1)
            }
        }
        self.skipped = skipped
        guard !snippets.isEmpty else {
            source = nil
            return
        }
        let nodes = method.signature.contains("Node?")
        let separator = method.types.contains(where: { $0.hasPrefix("inout ") }) ? "\n\n" : "\n"
        let body = snippets.joined(separator: separator).indented.indented
        source = (nodes ? "import LeetCode\n" : "") + """
        import Testing

        extension \(name) {
            static func verify(_ solve: \(method.signature)) {
        \(body)
            }
        }

        """
    }

    private static func render(_ example: Example, index: Int, method: Template.Method, outputIndex: Int?) -> String? {
        guard method.types.count == example.inputs.count, let expected = example.expectedOutput else { return nil }
        let inputNames = ["first", "second", "third"]
        let label = inputNames.indices.contains(index) ? inputNames[index] : "example\(index + 1)"
        var lines = [String]()
        var arguments = [String]()
        for (position, type) in method.types.enumerated() {
            let mutable = type.hasPrefix("inout ")
            let valueType = mutable ? String(type.dropFirst(6)) : type
            guard let literal = literal(example.inputs[position], type: valueType) else { return nil }
            if mutable || valueType.hasSuffix("Node?") {
                let variable = method.types.count == 1 || position == outputIndex ? label : "\(label)Input\(position)"
                let annotation = mutable && (literal == "[]" || valueType != "[Int]") ? ": " + valueType : ""
                lines.append("\(mutable ? "var" : "let") \(variable)\(annotation) = \(literal)")
                arguments.append((mutable ? "&" : "") + variable)
            } else {
                arguments.append(literal)
            }
        }

        let call = "solve(" + arguments.joined(separator: ", ") + ")"
        var actual = call
        var type = method.result
        if type == "Void" {
            guard let i = outputIndex, arguments.indices.contains(i), arguments[i].hasPrefix("&") else { return nil }
            lines.append(call)
            actual = String(arguments[i].dropFirst())
            type = String(method.types[i].dropFirst(6))
        }
        if type == "ListNode?" {
            actual = "Examples.values(\(actual))"
            type = "[Int]"
        } else if type == "TreeNode?" {
            actual = "Examples.levels(\(actual))"
            type = "[Int?]"
        }
        guard let value = literal(expected, type: type) else { return nil }
        let message = "示例 \(index + 1) · " + example.inputs.joined(separator: ", ")
        lines.append("#expect(\(actual) == \(value), \(String(reflecting: message)))")
        return lines.joined(separator: "\n")
    }

    private static func literal(_ text: String, type: String) -> String? {
        guard let value = try? JSONSerialization.jsonObject(with: Data(text.utf8), options: .fragmentsAllowed)
        else { return nil }
        return swift(value, type: type)
    }

    private static func swift(_ value: Any, type: String) -> String? {
        if type == "TreeNode?" || type == "ListNode?" {
            let tree = type == "TreeNode?"
            guard let array = swift(value, type: tree ? "[Int?]" : "[Int]") else { return nil }
            return "Examples.\(tree ? "tree" : "list")(\(array))"
        }
        if type.first == "[", type.last == "]", let values = value as? [Any] {
            let element = String(type.dropFirst().dropLast())
            let items = values.compactMap { swift($0, type: element) }
            guard items.count == values.count else { return nil }
            return "[" + items.joined(separator: ", ") + "]"
        }
        if let string = value as? String, type == "String" || (type == "Character" && string.count == 1) {
            return String(reflecting: string)
        }
        if type == "Int?", value is NSNull { return "nil" }
        guard let number = value as? NSNumber else { return nil }
        if CFGetTypeID(number) == CFBooleanGetTypeID() {
            return type == "Bool" ? String(number.boolValue) : nil
        }
        switch type {
        case "Int", "Int?", "Int64": return Int(number.stringValue).map { String($0) }
        case "Double": return number.doubleValue.isFinite ? String(number.doubleValue) : nil
        default: return nil
        }
    }
}
