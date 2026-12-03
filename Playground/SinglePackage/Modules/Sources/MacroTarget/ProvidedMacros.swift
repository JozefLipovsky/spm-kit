import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct MacroTargetMacros: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        MacroTarget.self
    ]
}
