//
//  Statement.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation

/// Parse the original HTML once. Markdown formatting must not change example values.
struct Statement {
    let markdown: String
    private let blocks: [String]

    init(html: String) throws {
        let document = try XMLDocument(
            xmlString: "<html><body>\(html)</body></html>",
            options: [.documentTidyHTML, .nodeLoadExternalEntitiesNever]
        )
        guard let body = try document.nodes(forXPath: "//body").first else {
            throw LeetCodeAPIError.invalidResponse
        }
        let block = "contains(concat(' ', normalize-space(@class), ' '), ' example-block ')"
        // A wrapper can contain several independent samples. Only pair leaf blocks.
        let examples = try body.nodes(forXPath: ".//*[self::pre or \(block)][not(.//*[self::pre or \(block)])]")
        blocks = examples.map { Self.render($0, plain: true) }
        markdown = Self.render(body)
            .replacing(/\n[ \t]*\n(?:[ \t]*\n)+/, with: "\n\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !markdown.isEmpty else { throw LeetCodeAPIError.invalidResponse }
    }

    func examples(for cases: [String]) -> [Example] {
        let pairs = blocks.compactMap(StatementExample.init)
        return cases.map { raw in
            let inputs = raw.split(whereSeparator: \.isNewline).map(String.init)
            guard inputs.allSatisfy(StatementExample.isValue) else {
                return Example(inputs: inputs, expectedOutput: nil)
            }
            let key = inputs.map(StatementExample.normalized)
            let matches = pairs.filter { $0.inputs == key }
            return Example(inputs: inputs, expectedOutput: matches.count == 1 ? matches[0].output : nil)
        }
    }

    private static func render(_ node: XMLNode, plain: Bool = false) -> String {
        if node.kind == .text {
            return (node.stringValue ?? "").replacingOccurrences(of: "\u{a0}", with: " ")
        }
        guard let element = node as? XMLElement else { return "" }
        let tag = element.name
        if tag == "script" || tag == "style" { return "" }
        let text = (node.children ?? []).map { render($0, plain: plain || tag == "pre") }.joined()
        switch tag {
        case "br": return "\n"
        case "p", "div", "ul", "ol": return "\n\n" + text + "\n\n"
        case "li": return "\n- " + text
        default: break
        }
        if plain { return text }
        if ["b", "strong", "em", "i"].contains(tag), text.allSatisfy(\.isWhitespace) { return text }
        switch tag {
        case "pre":
            // Markdown images must sit outside the fenced sample to remain visible.
            let images = (try? element.nodes(forXPath: ".//img")) ?? []
            let links = images.map { render($0) }.joined(separator: "\n")
            return "\n\n" + links + "\n\n```text\n" + text.trimmingCharacters(in: .newlines) + "\n```\n\n"
        case "code": return "`\(text)`"
        case "b", "strong": return "**\(text)**"
        case "em", "i": return "*\(text)*"
        case "sup": return "^\(text)"
        case "sub": return "<sub>\(text)</sub>"
        case "img":
            guard let source = element.attribute(forName: "src")?.stringValue else { return "" }
            return "![\(element.attribute(forName: "alt")?.stringValue ?? "")](\(source))"
        case "a":
            guard let url = element.attribute(forName: "href")?.stringValue else { return text }
            return "[\(text)](\(url))"
        default: return text
        }
    }
}
