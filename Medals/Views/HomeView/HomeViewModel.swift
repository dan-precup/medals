//
//  HomeViewModel.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import Foundation
import OSLog
import HealthKit

/// View model backing ``HomeView``.
@Observable
@MainActor
final class HomeViewModel: NumberFormatTrait {
    private struct Constants {
        static let tag = "HomeViewModel"
        static let workoutStartDateDelta = 15
    }

    /// Metric surfaced by the home screen.
    enum DataType {
        case calories, time, exercise
    }

    /// Lifecycle inputs the view forwards to the view model.
    enum Input {
        /// Fired once when the view is initially loaded.
        case viewIsLoaded
        /// Fired every time the view appears.
        case viewAppeared
    }
    private let healthkitService: any HealthkitService
    private let medalsService: any MedalsService
    /// The most recently fetched daily activity.
    private var dailyActivty = DailyActivity.empty(.now)

    /// Timestamp of the last successful fetch.
    var lastUpdateDate: Date = .now
    /// Error message currently surfaced to the user, or `nil` when none.
    var errorMesage: String?
    /// Whether a fetch is in progress.
    var isLoading = false
    /// Recent workouts.
    var workouts: [Workout] = []
    /// Grid items derived from the user's medals.
    var userMedals: [MedalsGridItem] = []
    /// Calories ring progress in `0...1`.
    var caloriesProgress: Double { progress(dailyActivty.calories, dailyActivty.caloriesGoal) }
    /// Exercise time ring progress in `0...1`.
    var exerciseTimeProgress: Double { progress(dailyActivty.exerciseMinutes, dailyActivty.exerciseMinutesGoal) }
    /// Steps ring progress in `0...1`.
    var stepsProgress: Double { progress(dailyActivty.steps, dailyActivty.stepsGoal) }

    /// Calories value formatted for display.
    var caloriesValueText: String { formatNumber(dailyActivty.calories) }
    /// Calories goal formatted for display.
    var caloriesGoalText: String { formatCalories(dailyActivty.caloriesGoal) }

    /// Exercise minutes value formatted for display as `HH:mm`.
    var exerciseTimeValueText: String { formatMinutes(dailyActivty.exerciseMinutes * 60) }
    /// Exercise minutes goal formatted for display as `HH:mm`.
    var exerciseTimeGoalText: String { formatMinutes(dailyActivty.exerciseMinutesGoal * 60) }

    /// Steps value formatted for display.
    var stepsValueText: String { formatNumber(dailyActivty.steps) }
    /// Steps goal formatted for display.
    var stepsGoalText: String { formatNumber(dailyActivty.stepsGoal, suffix: " steps") }

    /// Subtitle for the workouts section.
    var workoutsSubtitle: String { "Workouts you've completed in the last \(Constants.workoutStartDateDelta) days" }

    /// Creates a view model with the given services.
    /// - Parameters:
    ///   - healthkitService: Service used to read HealthKit data.
    ///   - medalsService: Service used to read medals.
    init(healthkitService: any HealthkitService, medalsService: any MedalsService) {
        self.healthkitService = healthkitService
        self.medalsService = medalsService
    }

    /// Handles a lifecycle input from the view.
    /// - Parameter input: The input to process.
    func trigger(_ input: Input) async {
        switch input {
        case .viewIsLoaded:
            do {
                try await healthkitService.requestAuthorization()
            }
            catch HealthkitServiceError.dataNotAvailableOnDevice {
                errorMesage = "Sorry, the device does not have any data on it."
            }
            
            catch {
                handleError(error, logMessage: "Requesting authorization failed")
            }
            
        case .viewAppeared:
            guard !isLoading else { return }
            isLoading = true
            defer {
                isLoading = false
            }
           
            do {
                userMedals =  try await medalsService.getUserMedals().map(
                    {
                        MedalsGridItem(
                            imageName: $0.type.imageName,
                            title: $0.type.name,
                            subtitle: medalSubtitle($0.type.dataType, value: $0.value),
                            reducedOpacity: false
                        )
                    })
            } catch {
                handleError(error, logMessage: "Cannot fetch medals")
            }
            
            do {
                async let dailyFetch = healthkitService.dailyActity(for: .now)
                async let workoutsFetch = healthkitService.workouts(
                    startDate: Calendar.current.date(byAdding: .day, value: -Constants.workoutStartDateDelta, to: .now) ?? .now,
                    endDate: .now
                )
                
                
                let (daily, workoutsData) = try await (dailyFetch, workoutsFetch)
                dailyActivty = daily
                workouts = workoutsData
                lastUpdateDate = .now
            } catch let HealthkitServiceError.queryFailed(queryError) {
                Logger().error("\(Constants.tag): Query failed: \(queryError)")
            } catch {
                handleError(error, logMessage: "Cannot fetch activity data")
            }
        }
    }
    
    /// Formats a medal's value based on its data type.
    /// - Parameters:
    ///   - medalDataType: The medal's data type.
    ///   - value: The raw value to format.
    /// - Returns: The formatted display string.
    private func medalSubtitle(_ medalDataType: MedalDataType, value: Double) -> String {
        switch medalDataType {
        case .time:
            Duration.seconds(value).formatted(.time(pattern: .hourMinuteSecond(padHourToLength: 2)))
        case .height:
            Measurement(value: value, unit: UnitLength.feet).formatted(.measurement(width: .abbreviated, usage: .asProvided))
        }
    }
    
    /// Returns `value / goal` clamped to `0` when the goal is not positive.
    /// - Parameters:
    ///   - value: Current value.
    ///   - goal: Target value.
    /// - Returns: A ratio in `0...` or `0` when `goal <= 0`.
    private func progress(_ value: Double, _ goal: Double) -> Double {
        goal > 0 ? value / goal : 0
    }

    /// Logs the error and surfaces a user-facing message.
    /// - Parameters:
    ///   - error: The error to log and surface.
    ///   - logMessage: Contextual message written to the log.
    private func handleError(_ error: any Error, logMessage: String) {
        let errorCode = (error as NSError).code
        Logger().error("\(Constants.tag): \(logMessage) [\(error)][\(errorCode)]")
        errorMesage = "Cannot fetch the required information. Please try again later.(error code: \(errorCode))"
    }
}

#if DEBUG

private struct PreviewHealthkitService: HealthkitService {
    func requestAuthorization() async throws {}
    
    func dailyActity(for date: Date) async throws -> DailyActivity {
        DailyActivity(
            date: date,
            steps: 7240,
            stepsGoal: 10000,
            calories: 420,
            caloriesGoal: 600,
            exerciseMinutes: 22,
            exerciseMinutesGoal: 30
        )
    }
    
    func workouts(startDate: Date, endDate: Date) async throws -> [Workout] {
        let now = Date.now
        return [
            Workout(
                id: UUID(),
                activityType: .running,
                start: now.addingTimeInterval(-3600),
                end: now.addingTimeInterval(-1800),
                duration: 1800,
                activeEnergyKcal: 310,
                distanceMeters: 5200,
                averageHeartRate: 148
            ),
            Workout(
                id: UUID(),
                activityType: .cycling,
                start: now.addingTimeInterval(-86400),
                end: now.addingTimeInterval(-82800),
                duration: 3600,
                activeEnergyKcal: 540,
                distanceMeters: 22000,
                averageHeartRate: 132
            ),
        ]
    }
}

private struct PreviewMedalsService: MedalsService {
    func getUserMedals() async throws -> [Medal] {
        [
            Medal(date: .now, type: .longestRun, value: 12600),
            Medal(date: .now, type: .fastest5K, value: 1512),
            Medal(date: .now, type: .halfMarathon, value: 6930),
            Medal(date: .now, type: .marathon, value: 6930),
            Medal(date: .now, type: .highestElevation, value: 6930),
            
        ]
    }
    
    func getAllMedalTypes() async throws -> [MedalType] { MedalType.allCases }
    func getMedalCategories() async throws -> [MedalCategory] { MedalCategory.allCases }
}

extension HomeViewModel {
    /// A view model prewired with in-memory sample data, for use in previews.
    static var preview: HomeViewModel {
        HomeViewModel(
            healthkitService: PreviewHealthkitService(),
            medalsService: PreviewMedalsService()
        )
    }
}

#endif
