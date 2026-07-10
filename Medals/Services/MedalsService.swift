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
        MedalsServiceImpl.mockMedals
    }
    
    func getAllMedalTypes() async throws -> [MedalType] {
        MedalType.allCases
    }
    
    func getMedalCategories() async throws -> [MedalCategory] {
        MedalCategory.allCases
    }
}

extension MedalsServiceImpl {
    static let mockMedals = [
        Medal(type: .longestRun, value: 20000),
        Medal(type: .highestElevation, value: 2530),
        Medal(type: .fastest5K, value: 1500),
        Medal(type: .tenK, value: 3600),
        Medal(type: .halfMarathon, value: 9000),
        Medal(type: .virtualHalfMarathonRace, value: 9000),
        Medal(type: .tokyoHakoneEkiden2020, value: 20000),
        Medal(type: .virtual10kRace, value: 3600),
        Medal(type: .hakoneEkiden, value: 20000),
        Medal(type: .mizunoSingaporeEkiden2015, value: 20000),
        Medal(type: .virtual5KRace, value: 1800),
        Medal(type: .virtualMarathonRace, value: 18000),
        
    ]
}
