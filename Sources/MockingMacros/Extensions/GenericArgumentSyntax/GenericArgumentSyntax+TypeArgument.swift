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
#if canImport(SwiftSyntax601)
            // The `expr` case is SPI in swift-syntax 601, so cast instead of
            // switching over `argument`.
            if let type = Syntax(self.argument).as(TypeSyntax.self) {
                type
            } else {
                TypeSyntax(
                    IdentifierTypeSyntax(
                        name: .identifier(
                            self.argument.trimmedDescription,
                            leadingTrivia: self.argument.leadingTrivia,
                            trailingTrivia: self.argument.trailingTrivia
                        )
                    )
                )
            }
#else
            self.argument
#endif
        }
        set {
#if canImport(SwiftSyntax601)
            if
                !Syntax(self.argument).is(TypeSyntax.self),
                newValue.description == self.typeArgument.description
            {
                return
            }

            self.argument = .type(newValue)
#else
            self.argument = newValue
#endif
        }
    }
}
