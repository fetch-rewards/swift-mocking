//
//  GenericArgumentSyntax+TypeArgument.swift
//
//  Copyright © 2026 Fetch.
//

import SwiftSyntax

extension GenericArgumentSyntax {

    /// The generic argument as a type.
    ///
    /// Starting with swift-syntax 601, a generic argument is either a type or,
    /// for value generics (`InlineArray<3, Int>`), an expression. An
    /// expression argument is read as an identifier type spelled like the
    /// expression, so a value generic parameter such as `N` can still be
    /// matched by name. Writing back an unchanged expression argument leaves
    /// it as an expression.
    var typeArgument: TypeSyntax {
        get {
            if let type = Syntax(self.argument).as(TypeSyntax.self) {
                return type
            }

            return TypeSyntax(
                IdentifierTypeSyntax(
                    name: .identifier(
                        self.argument.trimmedDescription,
                        leadingTrivia: self.argument.leadingTrivia,
                        trailingTrivia: self.argument.trailingTrivia
                    )
                )
            )
        }
        set {
            if
                !Syntax(self.argument).is(TypeSyntax.self),
                newValue.description == self.typeArgument.description
            {
                return
            }

            // `argument` is a `TypeSyntax` before swift-syntax 601 and a
            // type-or-expression enum after it. Both initialize from a syntax
            // node, which avoids `#if canImport(SwiftSyntax601)`: swift-syntax
            // 601.0.0 doesn't link that marker module into SwiftSyntax.
            if let newArgument = type(of: self.argument).init(newValue) {
                self.argument = newArgument
            }
        }
    }
}
