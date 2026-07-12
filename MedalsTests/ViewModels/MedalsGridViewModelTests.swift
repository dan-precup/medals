//
//  MedalsGridViewModelTests.swift
//  MedalsTests
//

import Foundation
import Testing
@testable import Medals

@MainActor
struct MedalsGridViewModelTests {

    private func makeViewModel(medals: MockMedalsService = MockMedalsService()) -> MedalsGridViewModel {
        MedalsGridViewModel(medalsService: medals)
    }

    // MARK: - Initial state

    @Test func initialStateIsEmpty() {
        let sut = makeViewModel()
        #expect(sut.isLoading == false)
        #expect(sut.errorMesage == nil)
        #expect(sut.sections.isEmpty)
    }

    // MARK: - viewHasLoaded happy path

    @Test func viewHasLoadedBuildsSectionsForEveryNonEmptyCategory() async {
        let svc = MockMedalsService()
        svc.userMedalsResult = .success([
            Medal(date: .now, type: .longestRun, value: 3600),
            Medal(date: .now, type: .fastest5K, value: 1500),
            Medal(date: .now, type: .virtual5KRace, value: 1800),
        ])
        let sut = makeViewModel(medals: svc)
        await sut.trigger(.viewHasLoaded)

        #expect(sut.errorMesage == nil)
        #expect(sut.isLoading == false)
        #expect(sut.sections.count == MedalCategory.allCases.count)

        #expect(sut.sections.contains { $0.leadingtitle == MedalCategory.personalRecords.title })
        #expect(sut.sections.contains { $0.leadingtitle == MedalCategory.virtualRaces.title })
    }

    @Test func personalRecordsSectionCarriesCountTrailingTitle() async {
        let svc = MockMedalsService()
        svc.userMedalsResult = .success([
            Medal(date: .now, type: .longestRun, value: 3600),
            Medal(date: .now, type: .fastest5K, value: 1500),
        ])
        let sut = makeViewModel(medals: svc)
        await sut.trigger(.viewHasLoaded)

        let personalRecords = sut.sections.first { $0.leadingtitle == MedalCategory.personalRecords.title }
        #expect(personalRecords != nil)

        let totalPRCount = MedalType.allCases.filter { $0.category == .personalRecords }.count
        #expect(personalRecords?.trailingTitle == "2/\(totalPRCount)")
    }

    @Test func virtualRacesSectionHasNoTrailingTitle() async {
        let sut = makeViewModel()
        await sut.trigger(.viewHasLoaded)

        let virtual = sut.sections.first { $0.leadingtitle == MedalCategory.virtualRaces.title }
        #expect(virtual != nil)
        #expect(virtual?.trailingTitle == nil)
    }

    @Test func itemsCountMatchesTotalMedalTypesPerCategory() async {
        let sut = makeViewModel()
        await sut.trigger(.viewHasLoaded)

        for section in sut.sections {
            let category = MedalCategory.allCases.first { $0.title == section.leadingtitle }
            let expected = MedalType.allCases.filter { $0.category == category }.count
            #expect(section.items.count == expected)
        }
    }

    @Test func unownedMedalsHaveReducedOpacityOwnedOnesDoNot() async {
        let svc = MockMedalsService()
        svc.userMedalsResult = .success([
            Medal(date: .now, type: .longestRun, value: 3600),
        ])
        let sut = makeViewModel(medals: svc)
        await sut.trigger(.viewHasLoaded)

        let allItems = sut.sections.flatMap(\.items)
        let owned = allItems.first { $0.title == MedalType.longestRun.name }
        let unowned = allItems.first { $0.title == MedalType.marathon.name }

        #expect(owned?.reducedOpacity == false)
        #expect(unowned?.reducedOpacity == true)
    }

    @Test func heightMedalSubtitleUsesFeetUnit() async {
        let sut = makeViewModel()
        await sut.trigger(.viewHasLoaded)

        let allItems = sut.sections.flatMap(\.items)
        let elev = allItems.first { $0.title == MedalType.highestElevation.name }
        #expect(elev?.subtitle.contains("ft") == true)
    }

    @Test func timeMedalSubtitleUsesTimePattern() async {
        let sut = makeViewModel()
        await sut.trigger(.viewHasLoaded)

        let allItems = sut.sections.flatMap(\.items)
        let run = allItems.first { $0.title == MedalType.longestRun.name }
        #expect(run?.subtitle.contains(":") == true)
    }

    // MARK: - Error handling

    @Test func viewHasLoadedSetsErrorMessageOnFailure() async {
        let svc = MockMedalsService()
        svc.userMedalsResult = .failure(NSError(domain: "test", code: 99))
        let sut = makeViewModel(medals: svc)
        await sut.trigger(.viewHasLoaded)

        #expect(sut.errorMesage?.contains("99") == true)
        #expect(sut.sections.isEmpty)
        #expect(sut.isLoading == false)
    }

    @Test func viewHasLoadedSkipsWhenAlreadyLoading() async {
        let svc = MockMedalsService()
        let sut = makeViewModel(medals: svc)
        sut.isLoading = true
        await sut.trigger(.viewHasLoaded)

        #expect(svc.getUserMedalsCallCount == 0)
        #expect(svc.getAllMedalTypesCallCount == 0)
        #expect(svc.getMedalCategoriesCallCount == 0)
    }

    // MARK: - Empty category filtering

    @Test func categoriesWithNoMedalTypesAreOmitted() async {
        let svc = MockMedalsService()
        svc.allTypesResult = .success(MedalType.allCases.filter { $0.category == .personalRecords })
        let sut = makeViewModel(medals: svc)
        await sut.trigger(.viewHasLoaded)

        #expect(sut.sections.count == 1)
        #expect(sut.sections.first?.leadingtitle == MedalCategory.personalRecords.title)
    }
}
