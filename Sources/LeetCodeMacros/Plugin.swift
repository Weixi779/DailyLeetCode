import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct LeetCodePlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [SolutionMacro.self]
}
