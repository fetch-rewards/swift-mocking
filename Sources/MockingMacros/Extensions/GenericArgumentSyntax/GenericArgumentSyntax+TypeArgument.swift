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
            switch self.argument {
            case let .expr(expression):
                TypeSyntax(
                    IdentifierTypeSyntax(
                        name: .identifier(
                            expression.trimmedDescription,
                            leadingTrivia: expression.leadingTrivia,
                            trailingTrivia: expression.trailingTrivia
                        )
                    )
                )
            case let .type(type):
                type
            }
#else
            self.argument
#endif
        }
        set {
#if canImport(SwiftSyntax601)
            if
                case .expr = self.argument,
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
