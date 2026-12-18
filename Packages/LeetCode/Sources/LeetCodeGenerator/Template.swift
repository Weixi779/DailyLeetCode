//
//  Template.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import Foundation
import SwiftParser
import SwiftSyntax

/// Read declarations only. Never copy a remote method body into the test target.
struct Template {
    struct Method {
        let declaration: String
        let types: [String]
        let result: String

        var signature: String {
            "(" + types.joined(separator: ", ") + ") -> " + result
        }

        var stub: String {
            declaration + " {\n    unimplemented()\n}"
        }

        init?(_ name: String, signature: FunctionSignatureSyntax) {
            guard signature.effectSpecifiers == nil else { return nil }
            var parameters = [String]()
            var types = [String]()
            for p in signature.parameterClause.parameters {
                let names = [p.firstName, p.secondName].compactMap { $0?.text }
                let type = p.type.trimmedDescription
                guard p.defaultValue == nil, p.ellipsis == nil, p.attributes.isEmpty,
                      names.allSatisfy(Template.identifier), Template.supports(type)
                else { return nil }
                parameters.append(names.joined(separator: " ") + ": " + type)
                types.append(type)
            }
            self.types = types
            result = signature.returnClause?.type.trimmedDescription ?? "Void"
            guard result == "Void" || Template.supports(result) else { return nil }
            declaration = name + "(" + parameters.joined(separator: ", ") + ")"
                + (signature.returnClause == nil ? "" : " -> " + result)
        }
    }

    private let className: String
    private let methods: [Method]

    var solution: Method? {
        className == "Solution" ? methods.first : nil
    }

    init?(_ source: String?) {
        guard let source else { return nil }
        let file = Parser.parse(source: source)
        guard !file.hasError, file.statements.count == 1,
              let type = file.statements.first?.item.as(ClassDeclSyntax.self),
              Self.identifier(type.name.text), type.genericParameterClause == nil
        else { return nil }
        className = type.name.text
        var declarations = [Method]()
        for member in type.memberBlock.members {
            let method: Method?
            if let function = member.decl.as(FunctionDeclSyntax.self),
               Self.identifier(function.name.text), function.genericParameterClause == nil {
                method = Method("func " + function.name.text, signature: function.signature)
            } else if let constructor = member.decl.as(InitializerDeclSyntax.self), className != "Solution" {
                method = Method("init", signature: constructor.signature)
            } else {
                return nil
            }
            guard let method else { return nil }
            declarations.append(method)
        }
        guard !declarations.isEmpty, className != "Solution" || declarations.count == 1 else { return nil }
        methods = declarations
    }

    private static func identifier(_ value: String) -> Bool {
        value.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) != nil
    }

    private static func supports(_ type: String) -> Bool {
        if type.hasPrefix("inout ") { return supports(String(type.dropFirst(6))) }
        if type.hasPrefix("[") && type.hasSuffix("]") {
            return !type.contains("Node?") && supports(String(type.dropFirst().dropLast()))
        }
        return ["Int", "Int64", "Bool", "Double", "String", "Character", "TreeNode?", "ListNode?"].contains(type)
    }

    func draft(name: String, round: Int? = nil, verified: Bool) -> String {
        let body: String
        if let solution {
            body = (verified ? "@Solution\n" : "") + solution.stub
        } else {
            let members = methods.map(\.stub).joined(separator: "\n\n")
            body = "class \(className) {\n\(members.indented)\n}"
        }
        var suite = (verified ? "@Suite\n" : "") + "struct \(round.map { "Round\($0)" } ?? name) {\n\(body.indented)\n}"
        if round != nil { suite = "extension \(name) {\n\(suite.indented)\n}" }
        return "import LeetCode\nimport Testing\n\n" + suite + "\n"
    }
}

extension String {
    var indented: String {
        split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.isEmpty ? "" : "    " + $0 }.joined(separator: "\n")
    }
}
