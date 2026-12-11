//
//  MockMemberNameComponents_SwiftSyntax602Tests.swift
//
//  Copyright © 2026 Fetch.
//

#if canImport(SwiftSyntax602)
import SwiftParser
import SwiftSyntax
import Testing
@testable import MockingMacros

/// Tests for syntax that swift-syntax 602 added or changed: inline array
/// types, `nonisolated(nonsending)` specifiers, and value generics.
struct MockMemberNameComponents_SwiftSyntax602Tests {

    // MARK: Typealiases

    typealias SUT = MockMemberNameComponents

    // MARK: Inline Array Tests

    @Test
    func methodInlineArrayTypeSugarParameter() {
        let sut = SUT(methodDeclaration: self.funcDecl("func foo(bar: [3 of Int]) {}"))
        #expect(sut.fullName == "fooBarInlineArrayOf3Int")
    }

    @Test
    func methodInlineArrayGenericTypeParameter() {
        let sut = SUT(methodDeclaration: self.funcDecl("func foo(bar: InlineArray<3, Int>) {}"))
        #expect(sut.fullName == "fooBarInlineArrayOf3Int")
    }

    // MARK: Nonisolated Type Specifier Tests

    @Test
    func methodNonisolatedNonsendingClosureParameter() {
        let sut = SUT(
            methodDeclaration: self.funcDecl(
                "func foo(bar: nonisolated(nonsending) () async -> Void) {}"
            )
        )
        #expect(sut.fullName == "fooBarNonisolatedNonsendingClosure")
    }

    @Test
    func methodNonisolatedNonsendingSpecifierDisambiguatesOtherwiseIdenticalMethods() {
        let nonsending = SUT(
            methodDeclaration: self.funcDecl(
                "func foo(bar: nonisolated(nonsending) () async -> Void) {}"
            )
        )
        let plain = SUT(methodDeclaration: self.funcDecl("func foo(bar: () async -> Void) {}"))
        #expect(nonsending.fullName != plain.fullName)
    }

    // MARK: Value Generic Tests

    @Test
    func methodValueGenericSameTypeRequirement() {
        let sut = SUT(
            methodDeclaration: self.funcDecl(
                "func foo<let count: Int>(bar: [count of Int]) where count == 3 {}"
            )
        )
        #expect(sut.fullName == "fooBarInlineArrayOfCountIntWhereCountIntCount3")
    }
}

// MARK: - Helpers

extension MockMemberNameComponents_SwiftSyntax602Tests {

    // MARK: SUT

    private func funcDecl(_ source: String) -> FunctionDeclSyntax {
        Parser.parse(source: source).statements.first!.item.as(FunctionDeclSyntax.self)!
    }
}
#endif
