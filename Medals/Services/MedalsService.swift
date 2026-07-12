//
//  MedalsService.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import Foundation

/// Provides access to medals earned by the user and to the medal catalog.
protocol MedalsService: Sendable {
    /// Returns medals the user has earned.
    /// - Returns: The user's earned medals.
    /// - Throws: An error if fetching fails.
    func getUserMedals() async throws -> [Medal]
    /// Returns every known medal type.
    /// - Returns: All medal types.
    /// - Throws: An error if fetching fails.
    func getAllMedalTypes() async throws -> [MedalType]
    /// Returns every known medal category.
    /// - Returns: All medal categories.
    /// - Throws: An error if fetching fails.
    func getMedalCategories() async throws -> [MedalCategory]
}

/// Default implementation of ``MedalsService`` backed by static mock data.
final class MedalsServiceImpl: MedalsService {

    /// Returns the user's earned medals.
    /// - Returns: Array of medals
    func getUserMedals() async throws -> [Medal] {
        MedalsServiceImpl.mockMedals
    }

    /// Returns every known medal type.
    /// - Returns: Array of medal types
    func getAllMedalTypes() async throws -> [MedalType] {
        MedalType.allCases
    }

    /// Returns every known medal category.
    /// - Returns: An array of medal categories
    func getMedalCategories() async throws -> [MedalCategory] {
        MedalCategory.allCases
    }
}

extension MedalsServiceImpl {
    /// Static sample data used while a real backend is not wired up.
    static let mockMedals = [
        Medal(date: .now, type: .longestRun, value: 20000),
        Medal(date: Calendar.current.date(byAdding: .day, value: -10, to: .now) ?? .now, type: .highestElevation, value: 2530),
        Medal(date: Calendar.current.date(byAdding: .day, value: -5, to: .now) ?? .now, type: .fastest5K, value: 1500),
        Medal(date: Calendar.current.date(byAdding: .day, value: -8, to: .now) ?? .now, type: .tenK, value: 3600),
        Medal(date: Calendar.current.date(byAdding: .day, value: -2, to: .now) ?? .now, type: .halfMarathon, value: 9000),
        Medal(date: Calendar.current.date(byAdding: .day, value: -9, to: .now) ?? .now, type: .virtualHalfMarathonRace, value: 9000),
        Medal(date: Calendar.current.date(byAdding: .day, value: -4, to: .now) ?? .now, type: .tokyoHakoneEkiden2020, value: 20000),
        Medal(date: Calendar.current.date(byAdding: .day, value: -20, to: .now) ?? .now, type: .virtual10kRace, value: 3600),
        Medal(date: Calendar.current.date(byAdding: .day, value: -11, to: .now) ?? .now, type: .hakoneEkiden, value: 20000),
        Medal(date: Calendar.current.date(byAdding: .day, value: -22, to: .now) ?? .now, type: .mizunoSingaporeEkiden2015, value: 20000),
        Medal(date: Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now, type: .virtual5KRace, value: 1800),
        Medal(date: Calendar.current.date(byAdding: .day, value: -3, to: .now) ?? .now, type: .virtualMarathonRace, value: 18000),
        
    ]
}
