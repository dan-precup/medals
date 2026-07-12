//
//  MockHealthkitService.swift
//  MedalsTests
//

import Foundation
@testable import Medals

final class MockHealthkitService: HealthkitService, @unchecked Sendable {
    var authorizationResult: Result<Void, Error> = .success(())
    var dailyActivityResult: Result<DailyActivity, Error> = .success(.empty(.now))
    var workoutsResult: Result<[Workout], Error> = .success([])

    private(set) var requestAuthorizationCallCount = 0
    private(set) var dailyActivityCallCount = 0
    private(set) var workoutsCallCount = 0
    private(set) var lastDailyActivityDate: Date?
    private(set) var lastWorkoutsStartDate: Date?
    private(set) var lastWorkoutsEndDate: Date?

    func requestAuthorization() async throws {
        requestAuthorizationCallCount += 1
        try authorizationResult.get()
    }

    func dailyActity(for date: Date) async throws -> DailyActivity {
        dailyActivityCallCount += 1
        lastDailyActivityDate = date
        return try dailyActivityResult.get()
    }

    func workouts(startDate: Date, endDate: Date) async throws -> [Workout] {
        workoutsCallCount += 1
        lastWorkoutsStartDate = startDate
        lastWorkoutsEndDate = endDate
        return try workoutsResult.get()
    }
}
