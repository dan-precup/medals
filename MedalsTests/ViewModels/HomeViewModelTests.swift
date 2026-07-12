//
//  HomeViewModelTests.swift
//  MedalsTests
//

import Foundation
import HealthKit
import Testing
@testable import Medals

@MainActor
struct HomeViewModelTests {

    private func makeViewModel(
        healthkit: MockHealthkitService = MockHealthkitService(),
        medals: MockMedalsService = MockMedalsService()
    ) -> HomeViewModel {
        HomeViewModel(healthkitService: healthkit, medalsService: medals)
    }

    // MARK: - Initial state

    @Test func initialStateIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.isLoading == false)
        #expect(vm.errorMesage == nil)
        #expect(vm.workouts.isEmpty)
        #expect(vm.userMedals.isEmpty)
        #expect(vm.caloriesValueText == "0")
        #expect(vm.stepsValueText == "0")
        #expect(vm.exerciseTimeValueText == "00:00")
    }

    @Test func workoutsSubtitleContainsDayWindow() {
        let vm = makeViewModel()
        #expect(vm.workoutsSubtitle.contains("15"))
    }

    // MARK: - Progress values

    @Test func progressValuesAreComputedFromDailyActivity() async {
        let hk = MockHealthkitService()
        hk.dailyActivityResult = .success(
            DailyActivity(
                date: .now,
                steps: 5000,
                stepsGoal: 10000,
                calories: 300,
                caloriesGoal: 600,
                exerciseMinutes: 15,
                exerciseMinutesGoal: 30
            )
        )
        let vm = makeViewModel(healthkit: hk)
        await vm.trigger(.viewAppeared)

        #expect(vm.stepsProgress == 0.5)
        #expect(vm.caloriesProgress == 0.5)
        #expect(vm.exerciseTimeProgress == 0.5)
    }

    @Test func progressReturnsZeroWhenGoalIsZero() {
        let vm = makeViewModel()
        // default dailyActivty is .empty() so all goals are 0
        #expect(vm.stepsProgress == 0)
        #expect(vm.caloriesProgress == 0)
        #expect(vm.exerciseTimeProgress == 0)
    }

    // MARK: - Formatted text

    @Test func caloriesGoalTextEndsWithCalUnit() async {
        let hk = MockHealthkitService()
        hk.dailyActivityResult = .success(
            DailyActivity(date: .now, steps: 0, stepsGoal: 0,
                          calories: 0, caloriesGoal: 600,
                          exerciseMinutes: 0, exerciseMinutesGoal: 30)
        )
        let vm = makeViewModel(healthkit: hk)
        await vm.trigger(.viewAppeared)

        #expect(vm.caloriesGoalText.hasSuffix(" cal"))
        #expect(vm.caloriesGoalText.contains("600"))
    }

    @Test func stepsGoalTextHasStepsSuffix() async {
        let hk = MockHealthkitService()
        hk.dailyActivityResult = .success(
            DailyActivity(date: .now, steps: 1234, stepsGoal: 10000,
                          calories: 0, caloriesGoal: 0,
                          exerciseMinutes: 0, exerciseMinutesGoal: 0)
        )
        let vm = makeViewModel(healthkit: hk)
        await vm.trigger(.viewAppeared)

        #expect(vm.stepsGoalText.hasSuffix(" steps"))
        #expect(vm.stepsGoalText.contains("10"))
        #expect(vm.stepsValueText.contains("1"))
    }

    // MARK: - viewIsLoaded

    @Test func viewIsLoadedRequestsAuthorization() async {
        let hk = MockHealthkitService()
        let vm = makeViewModel(healthkit: hk)
        await vm.trigger(.viewIsLoaded)
        #expect(hk.requestAuthorizationCallCount == 1)
        #expect(vm.errorMesage == nil)
    }

    @Test func viewIsLoadedSurfacesDataNotAvailableMessage() async {
        let hk = MockHealthkitService()
        hk.authorizationResult = .failure(HealthkitServiceError.dataNotAvailableOnDevice)
        let vm = makeViewModel(healthkit: hk)
        await vm.trigger(.viewIsLoaded)
        #expect(vm.errorMesage == "Sorry, the device does not have any data on it.")
    }

    @Test func viewIsLoadedSurfacesGenericErrorMessage() async {
        let hk = MockHealthkitService()
        hk.authorizationResult = .failure(NSError(domain: "test", code: 42))
        let vm = makeViewModel(healthkit: hk)
        await vm.trigger(.viewIsLoaded)
        #expect(vm.errorMesage?.contains("42") == true)
    }

    // MARK: - viewAppeared

    @Test func viewAppearedPopulatesDailyActivityMedalsAndWorkouts() async {
        let hk = MockHealthkitService()
        let daily = DailyActivity(
            date: .now, steps: 100, stepsGoal: 200,
            calories: 50, caloriesGoal: 100,
            exerciseMinutes: 5, exerciseMinutesGoal: 10
        )
        let workout = Workout(
            id: UUID(),
            activityType: .running,
            start: .now.addingTimeInterval(-3600),
            end: .now,
            duration: 3600,
            activeEnergyKcal: 400,
            distanceMeters: 8000,
            averageHeartRate: 140
        )
        hk.dailyActivityResult = .success(daily)
        hk.workoutsResult = .success([workout])

        let medalsSvc = MockMedalsService()
        medalsSvc.userMedalsResult = .success([
            Medal(date: .now, type: .longestRun, value: 12000),
            Medal(date: .now, type: .highestElevation, value: 500),
        ])

        let vm = makeViewModel(healthkit: hk, medals: medalsSvc)
        await vm.trigger(.viewAppeared)

        #expect(vm.isLoading == false)
        #expect(vm.errorMesage == nil)
        #expect(vm.stepsValueText == "100")
        #expect(vm.workouts.count == 1)
        #expect(vm.userMedals.count == 2)

        // Time-typed medal subtitle should be an hh:mm:ss pattern
        let runItem = vm.userMedals.first { $0.title == MedalType.longestRun.name }
        #expect(runItem != nil)
        #expect(runItem?.reducedOpacity == false)
        #expect(runItem?.subtitle.contains(":") == true)

        // Height-typed medal subtitle should mention a length unit (ft)
        let elevItem = vm.userMedals.first { $0.title == MedalType.highestElevation.name }
        #expect(elevItem != nil)
        #expect(elevItem?.subtitle.contains("500 ft") == true)
    }

    @Test func viewAppearedRequestsWorkoutsForLast15Days() async throws {
        let hk = MockHealthkitService()
        let vm = makeViewModel(healthkit: hk)
        await vm.trigger(.viewAppeared)

        let start = try #require(hk.lastWorkoutsStartDate)
        let end = try #require(hk.lastWorkoutsEndDate)
        let days = Calendar.current.dateComponents([.day], from: start, to: end).day ?? 0
        #expect(days == 15)
    }

    @Test func viewAppearedSetsErrorMessageOnFailure() async {
        let hk = MockHealthkitService()
        hk.dailyActivityResult = .failure(NSError(domain: "test", code: 7))
        let vm = makeViewModel(healthkit: hk)
        await vm.trigger(.viewAppeared)

        #expect(vm.errorMesage?.contains("7") == true)
        #expect(vm.isLoading == false)
    }

    @Test func viewAppearedResetsLoadingFlagOnError() async {
        let hk = MockHealthkitService()
        hk.workoutsResult = .failure(NSError(domain: "test", code: 1))
        let vm = makeViewModel(healthkit: hk)
        await vm.trigger(.viewAppeared)
        #expect(vm.isLoading == false)
    }

    @Test func viewAppearedSkipsWhenAlreadyLoading() async {
        let hk = MockHealthkitService()
        let medals = MockMedalsService()
        let vm = makeViewModel(healthkit: hk, medals: medals)
        vm.isLoading = true
        await vm.trigger(.viewAppeared)
        #expect(hk.dailyActivityCallCount == 0)
        #expect(hk.workoutsCallCount == 0)
        #expect(medals.getUserMedalsCallCount == 0)
    }
}
