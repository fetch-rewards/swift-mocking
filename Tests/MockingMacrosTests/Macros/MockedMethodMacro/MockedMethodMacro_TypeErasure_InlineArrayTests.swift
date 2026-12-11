//
//  MockedMethodMacro_TypeErasure_InlineArrayTests.swift
//
//  Copyright © 2026 Fetch.
//

#if canImport(MockingMacros) && canImport(SwiftSyntax602)
import SwiftParser
import SwiftSyntax
import Testing
@testable import MockingMacros

struct MockedMethodMacro_TypeErasure_InlineArrayTests {

    // MARK: Inline Array Type Sugar Tests

    @Test
    func inlineArrayTypeWithConcreteElement() {
        let (type, didTypeErase) = self.typeErasedParameterType(
            "func method(parameter: [3 of Int])"
        )

        #expect(type == "[3 of Int]")
        #expect(!didTypeErase)
    }

    @Test
    func inlineArrayTypeWithGenericElement() {
        let (type, didTypeErase) = self.typeErasedParameterType(
            "func method<Value>(parameter: [3 of Value])"
        )

        #expect(type == "[3 of Any]")
        #expect(didTypeErase)
    }

    @Test
    func inlineArrayTypeWithValueGenericCount() {
        let (type, didTypeErase) = self.typeErasedParameterType(
            "func method<let count: Int, Value>(parameter: [count of Value])"
        )

        #expect(type == "Any")
        #expect(didTypeErase)
    }

    // MARK: Inline Array Generic Type Tests

    @Test
    func inlineArrayGenericTypeWithConcreteElement() {
        let (type, didTypeErase) = self.typeErasedParameterType(
            "func method(parameter: InlineArray<3, Int>)"
        )

        #expect(type == "InlineArray<3, Int>")
        #expect(!didTypeErase)
    }

    @Test
    func inlineArrayGenericTypeWithGenericElement() {
        let (type, didTypeErase) = self.typeErasedParameterType(
            "func method<Value>(parameter: InlineArray<3, Value>)"
        )

        #expect(type == "Any")
        #expect(didTypeErase)
    }
}

// MARK: - Helpers

extension MockedMethodMacro_TypeErasure_InlineArrayTests {

    /// Returns the type-erased type of the first parameter of the provided
    /// method declaration, and whether it was type-erased.
    private func typeErasedParameterType(_ source: String) -> (String, Bool) {
        let declaration = Parser.parse(source: source)
            .statements.first!.item.as(FunctionDeclSyntax.self)!
        let parameter = declaration.signature.parameterClause.parameters.first!
        let (type, didTypeErase) = MockedMethodMacro.type(
            parameter.type,
            typeErasedIfNecessaryUsing: declaration.genericParameterClause?.parameters,
            typeConstrainedBy: declaration.genericWhereClause
        )

        return (type.trimmedDescription, didTypeErase)
    }
}
#endif
