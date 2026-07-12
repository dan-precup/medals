//
//  MockMedalsService.swift
//  MedalsTests
//

import Foundation
@testable import Medals

final class MockMedalsService: MedalsService, @unchecked Sendable {
    var userMedalsResult: Result<[Medal], Error> = .success([])
    var allTypesResult: Result<[MedalType], Error> = .success(MedalType.allCases)
    var categoriesResult: Result<[MedalCategory], Error> = .success(MedalCategory.allCases)

    private(set) var getUserMedalsCallCount = 0
    private(set) var getAllMedalTypesCallCount = 0
    private(set) var getMedalCategoriesCallCount = 0

    func getUserMedals() async throws -> [Medal] {
        getUserMedalsCallCount += 1
        return try userMedalsResult.get()
    }

    func getAllMedalTypes() async throws -> [MedalType] {
        getAllMedalTypesCallCount += 1
        return try allTypesResult.get()
    }

    func getMedalCategories() async throws -> [MedalCategory] {
        getMedalCategoriesCallCount += 1
        return try categoriesResult.get()
    }
}
