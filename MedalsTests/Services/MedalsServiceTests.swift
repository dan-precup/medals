//
//  MedalsServiceTests.swift
//  MedalsTests
//

import Foundation
import Testing
@testable import Medals

@MainActor
struct MedalsServiceTests {

    @Test func getAllMedalTypesReturnsEveryCase() async throws {
        let service = MedalsServiceImpl()
        let types = try await service.getAllMedalTypes()
        #expect(types.count == MedalType.allCases.count)
        #expect(Set(types.map(\.rawValue)) == Set(MedalType.allCases.map(\.rawValue)))
    }

    @Test func getMedalCategoriesReturnsEveryCase() async throws {
        let service = MedalsServiceImpl()
        let categories = try await service.getMedalCategories()
        #expect(categories.count == MedalCategory.allCases.count)
        #expect(Set(categories.map(\.rawValue)) == Set(MedalCategory.allCases.map(\.rawValue)))
    }

    @Test func getUserMedalsReturnsMockList() async throws {
        let service = MedalsServiceImpl()
        let medals = try await service.getUserMedals()
        #expect(medals.count == MedalsServiceImpl.mockMedals.count)
        #expect(!medals.isEmpty)
    }

    @Test func getUserMedalsHasUniqueTypes() async throws {
        let service = MedalsServiceImpl()
        let medals = try await service.getUserMedals()
        let types = medals.map(\.type.rawValue)
        #expect(Set(types).count == types.count, "mockMedals should not contain duplicate types")
    }
}
