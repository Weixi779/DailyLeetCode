//
//  Plugin.swift
//  LeetCode
//
//  Created by weixi on 2026/12/18.
//

import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct LeetCodePlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [SolutionMacro.self]
}
