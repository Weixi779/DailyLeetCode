//
//  SolutionMacro.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

struct SolutionMacro: PeerMacro {
    static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let method = declaration.as(FunctionDeclSyntax.self),
              method.body != nil,
              method.signature.effectSpecifiers == nil,
              method.genericParameterClause == nil,
              !method.modifiers.contains(where: { ["static", "class"].contains($0.name.text) })
        else {
            throw MacroExpansionErrorMessage("@Solution 需要一个同步、非泛型、不抛错的实例方法")
        }

        // Dropping an unknown scope could silently test an outer method with the same name.
        let scopes = try context.lexicalContext.reversed().map { scope -> String in
            if let type = scope.as(StructDeclSyntax.self) { return type.name.text }
            if let ext = scope.as(ExtensionDeclSyntax.self) { return ext.extendedType.trimmedDescription }
            throw MacroExpansionErrorMessage("@Solution 仅支持 struct 和 extension，题目和轮次请使用 struct")
        }
        let receiver = scopes.joined(separator: ".")
        guard let problem = receiver.split(separator: ".").first else {
            throw MacroExpansionErrorMessage("@Solution 需要放在题目 struct 或它的 extension 中")
        }

        let arguments = try forwardedArguments(of: method)
        let test = isPlaceholder(method) ? #"@Test(.disabled("未作答"))"# : "@Test"
        let name = method.name.text
        let binding = method.modifiers.contains { $0.name.text == "mutating" } ? "var" : "let"
        return ["""
        struct \(raw: name)Examples {
            \(raw: test)
            func check() {
                \(raw: problem).verify {
                    \(raw: binding) solution = \(raw: receiver)()
                    return solution.\(raw: name)(\(raw: arguments))
                }
            }
        }
        """]
    }

    private static func forwardedArguments(of method: FunctionDeclSyntax) throws -> String {
        try method.signature.parameterClause.parameters.enumerated().map { index, parameter in
            guard parameter.ellipsis == nil else {
                throw MacroExpansionErrorMessage("@Solution 不支持可变参数，请直接写 @Test")
            }
            let label = parameter.firstName.text
            let prefix = label == "_" ? "" : label + ": "
            let isInOut = parameter.type.as(AttributedTypeSyntax.self)?.specifiers.contains {
                $0.trimmedDescription == "inout"
            } == true
            return prefix + (isInOut ? "&" : "") + "$\(index)"
        }.joined(separator: ", ")
    }

    private static func isPlaceholder(_ method: FunctionDeclSyntax) -> Bool {
        guard let statements = method.body?.statements, statements.count == 1,
              let call = statements.first?.item.as(FunctionCallExprSyntax.self)
        else { return false }
        return call.calledExpression.as(DeclReferenceExprSyntax.self)?.baseName.text == "unimplemented"
            && call.arguments.isEmpty && call.trailingClosure == nil
    }
}
