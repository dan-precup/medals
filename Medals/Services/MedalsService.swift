//
//  MedalsService.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import Foundation

protocol MedalsService: Sendable {
    func getUserMedals() async throws -> [Medal]
    func getAllMedalTypes() async throws -> [MedalType]
    func getMedalCategories() async throws -> [MedalCategory]
}

final class MedalsServiceImpl: MedalsService {
    
    func getUserMedals() async throws -> [Medal] {
        Medal.mock
    }
    
    func getAllMedalTypes() async throws -> [MedalType] {
        MedalType.allCases
    }
    
    func getMedalCategories() async throws -> [MedalCategory] {
        MedalCategory.allCases
    }
}
