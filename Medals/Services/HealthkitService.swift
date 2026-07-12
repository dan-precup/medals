//
//  HealthkitService.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import Foundation
import HealthKit
import OSLog

/// A single day's activity totals and goals derived from HealthKit, and used temporarily to gather data
private struct ActivitySummary {
    /// Calories burned that day.
    let calories: Double
    /// Calorie goal for that day.
    let caloriesGoal: Double
    /// Exercise minutes recorded that day.
    let exerciseMinutes: Double
    /// Exercise minute goal for that day.
    let exerciseMinutesGoal: Double
}

/// Reads workouts and daily activity from HealthKit.
protocol HealthkitService: Sendable {
    /// Returns the aggregated activity for the given day.
    /// - Parameter date: Any point in time within the day of interest.
    /// - Returns: A ``DailyActivity`` for that day.
    /// - Throws: A ``HealthkitServiceError`` on failure.
    func dailyActity(for date: Date) async throws -> DailyActivity
    /// Returns workouts recorded within the given date range.
    /// - Parameters:
    ///   - startDate: Inclusive lower bound of the range.
    ///   - endDate: Exclusive upper bound of the range.
    /// - Returns: Workouts sorted by start date, most recent first.
    /// - Throws: A ``HealthkitServiceError`` on failure.
    func workouts(startDate: Date, endDate: Date) async throws -> [Workout]
    /// Requests HealthKit read authorization if it has not already been asked.
    /// - Throws: ``HealthkitServiceError/dataNotAvailableOnDevice`` when HealthKit is unavailable, or the underlying HealthKit error.
    func requestAuthorization() async throws
}

/// Errors raised by ``HealthkitService`` implementations.
enum HealthkitServiceError: Error {
    /// HealthKit is not available on the current device.
    case dataNotAvailableOnDevice
    /// The underlying HealthKit query failed.
    case queryFailed(Error)
    /// The query returned no statistic data.
    case statisticDataMissing
}

/// HealthKit-backed implementation of ``HealthkitService``.
final class HealthkitServiceImpl: HealthkitService {
    
    private struct Constants {
        static let tag = "HealthkitServiceImpl"
        static let excerciseTimeGoal: Double = 60
        static let caloriesGoal: Double = 60
        static let stepsGoal: Double = 10000
    }
    
    private let hkStore = HKHealthStore()
    private static let workoutQType = HKWorkoutType.workoutType()
    private static let activeEnergyQType = HKQuantityType(.activeEnergyBurned)
    private static let exerciseTimeQType = HKQuantityType(.appleExerciseTime)
    private static let stepsQType = HKQuantityType(.stepCount)
    private static let readTypes: Set<HKObjectType> = [activeEnergyQType, exerciseTimeQType, stepsQType, HKObjectType.activitySummaryType(), workoutQType]
    
    /// Requests HealthKit read authorization for the service's read types.
    /// - Throws: ``HealthkitServiceError/dataNotAvailableOnDevice`` when HealthKit is unavailable, or the underlying HealthKit error.
    func requestAuthorization() async throws {
//        guard HKHealthStore.isHealthDataAvailable() else {
//            throw HealthkitServiceError.dataNotAvailableOnDevice
//        }
//        guard try await hkStore.statusForAuthorizationRequest(toShare: [], read: Self.readTypes) != .unnecessary else { return }
        try await hkStore.requestAuthorization(toShare: [], read: Self.readTypes)
    }

    /// Returns the aggregated activity for the given day.
    /// - Parameter date: Any point in time within the day of interest.
    /// - Returns: A ``DailyActivity`` for that day.
    func dailyActity(for date: Date) async throws -> DailyActivity {
        let startDate = Calendar.current.startOfDay(for: date)
        let endDate = Calendar.current.date(byAdding: .day, value: 1, to: startDate) ?? .now
        
        var activitySummary: ActivitySummary?
        do {
            activitySummary = try await fetchActivityGoals(startDate: startDate, endDate: endDate).first
        } catch {
            Logger().error("\(Constants.tag): Cannot fetch activity goals: \(error)")
        }
        
        if let activitySummary {
            let steps = try await fetchStatistic(for: Self.stepsQType, unit: .count(), startDate: startDate, endDate: endDate)
            return DailyActivity(
                date: date,
                steps: steps,
                stepsGoal: Constants.stepsGoal,
                calories: activitySummary.calories,
                caloriesGoal: activitySummary.caloriesGoal,
                exerciseMinutes: activitySummary.exerciseMinutes,
                exerciseMinutesGoal: activitySummary.exerciseMinutesGoal,
            )
        }
        
        return try await makeDailyActivityWithStatisticsQuery(baseDate: date, startDate: startDate, endDate: endDate)
    }

    /// Returns workouts recorded within the given date range.
    /// - Parameters:
    ///   - startDate: Inclusive lower bound of the range.
    ///   - endDate: Exclusive upper bound of the range.
    /// - Returns: Workouts sorted by start date, most recent first.
    func workouts(startDate: Date, endDate: Date) async throws -> [Workout] {
        try await withCheckedThrowingContinuation { [weak self] continuation in
            let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate)
            let sortDescriptor = NSSortDescriptor(
                key: HKSampleSortIdentifierStartDate, ascending: false
            )
            let query = HKSampleQuery(sampleType: Self.workoutQType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sortDescriptor]) { _, samples, error in
                if let error {
                    continuation.resume(throwing: HealthkitServiceError.queryFailed(error))
                    return
                }

                guard let samples else {
                    continuation.resume(throwing: HealthkitServiceError.statisticDataMissing)
                    return
                }
                
                let workouts = samples.compactMap { sample -> Workout? in
                    guard let workout = sample as? HKWorkout else { return nil }
                    
                    let calories = workout.statistics(for: HKQuantityType(.activeEnergyBurned))?.sumQuantity()?.doubleValue(for: .kilocalorie())
                    let quantityType = switch workout.workoutActivityType {
                    case .cycling, .handCycling:
                        HKQuantityType(.distanceCycling)
                    case .rowing:
                        HKQuantityType(.distanceRowing)
                    case .swimming:
                        HKQuantityType(.distanceSwimming)
                    default:
                        HKQuantityType(.distanceWalkingRunning)
                    }
                    let distance = workout.statistics(for: quantityType)?.sumQuantity()?.doubleValue(for: .meter())
                    let heartRate = workout.statistics(for: HKQuantityType(.heartRate))?.averageQuantity()?.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
                    
                    return Workout(id: workout.uuid,
                                   activityType: workout.workoutActivityType,
                                   start: startDate,
                                   end: endDate,
                                   duration: workout.duration,
                                   activeEnergyKcal: calories,
                                   distanceMeters: distance,
                                   averageHeartRate: heartRate)
                }
                
                continuation.resume(returning: workouts)
            }
            
            self?.hkStore.execute(query)
        }
    }
    
    /// Builds a ``DailyActivity`` by concurrently issuing statistics queries for steps, exercise time and calories.
    /// - Parameters:
    ///   - baseDate: The date the resulting activity is anchored to.
    ///   - startDate: Inclusive lower bound of the query range.
    ///   - endDate: Exclusive upper bound of the query range.
    /// - Returns: A ``DailyActivity`` composed of the summed statistics.
    /// - Throws: A ``HealthkitServiceError`` on failure.
    private func makeDailyActivityWithStatisticsQuery(baseDate: Date, startDate: Date, endDate: Date) async throws -> DailyActivity {
        async let fetchedSteps = fetchStatistic(for: Self.stepsQType, unit: .count(), startDate: startDate, endDate: endDate)
        async let fetchedExerciseTime = fetchStatistic(for: Self.exerciseTimeQType, unit: .minute(), startDate: startDate, endDate: endDate)
        async let fetchedCalories = fetchStatistic(for: Self.activeEnergyQType, unit: .kilocalorie(), startDate: startDate, endDate: endDate)
        
        let (steps, exerciseTime, calories) = try await (fetchedSteps, fetchedExerciseTime, fetchedCalories)
      
        return DailyActivity(
            date: baseDate,
            steps: steps,
            stepsGoal: Constants.stepsGoal,
            calories: calories,
            caloriesGoal: Constants.caloriesGoal,
            exerciseMinutes: exerciseTime,
            exerciseMinutesGoal: Constants.excerciseTimeGoal)
    }

    /// Fetches per-day activity summaries between the given dates.
    /// - Parameters:
    ///   - startDate: Inclusive lower bound of the range.
    ///   - endDate: Exclusive upper bound of the range.
    /// - Returns: One summary per day in range.
    /// - Throws: A ``HealthkitServiceError`` on failure.
    private func fetchActivityGoals(startDate: Date, endDate: Date) async throws -> [ActivitySummary] {
        try await withCheckedThrowingContinuation { [weak self] continuation in
            let calendar = Calendar.current
            var startComps = calendar.dateComponents([.year, .month, .day], from: startDate)
            var endComps = calendar.dateComponents([.year, .month, .day], from: endDate)
            startComps.calendar = calendar
            endComps.calendar = calendar
            
            let query = HKActivitySummaryQuery(predicate: HKQuery.predicate(forActivitySummariesBetweenStart: startComps, end: endComps)) { _, summaries, error in
                if let error {
                    continuation.resume(throwing: HealthkitServiceError.queryFailed(error))
                    return
                }
                
                guard let summaries else {
                    continuation.resume(throwing: HealthkitServiceError.statisticDataMissing)
                    return
                }
                
                let goals = summaries.compactMap { summary in
                    ActivitySummary(calories: summary.activeEnergyBurned.doubleValue(for: .kilocalorie()),
                                    caloriesGoal: summary.activeEnergyBurnedGoal.doubleValue(for: .kilocalorie()),
                                    exerciseMinutes: summary.appleExerciseTime.doubleValue(for: .minute()),
                                    exerciseMinutesGoal: summary.exerciseTimeGoal?.doubleValue(for: .minute()) ?? Double(Constants.excerciseTimeGoal)
                    )
                }
                
                continuation.resume(returning: goals)
            }
            
            self?.hkStore.execute(query)
        }
    }
    
    /// Returns the summed statistic for a quantity type in the given range, converted to the given unit.
    /// - Parameters:
    ///   - quantityType: The HealthKit quantity type to query.
    ///   - unit: Unit to convert the summed quantity to.
    ///   - startDate: Inclusive lower bound of the range.
    ///   - endDate: Exclusive upper bound of the range.
    /// - Returns: The summed value expressed in `unit`.
    /// - Throws: A ``HealthkitServiceError`` on failure.
    private func fetchStatistic(for quantityType: HKQuantityType, unit: HKUnit, startDate: Date, endDate: Date) async throws -> Double {
        try await withCheckedThrowingContinuation { [weak self] continuation in
            let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate)
            let query = HKStatisticsQuery(quantityType: quantityType, quantitySamplePredicate: predicate) { _, statistic, error in
                if let error {
                    continuation.resume(throwing: HealthkitServiceError.queryFailed(error))
                    return
                }
                
                guard let sum = statistic?.sumQuantity() else {
                    continuation.resume(throwing: HealthkitServiceError.statisticDataMissing)
                    return
                }
                
                continuation.resume(returning: sum.doubleValue(for: unit))
            }
            
            self?.hkStore.execute(query)
        }
    }
}
