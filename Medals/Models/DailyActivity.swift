//
//  DailyActivity.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import Foundation

/// A model representing the activity the user did on a particular day
struct DailyActivity {
    
    /// Date in question
    let date: Date
    
    /// The steps
    let steps: Double
    
    /// The steps goal
    let stepsGoal: Double
    
    /// Calories expended
    let calories: Double
    
    /// Calories goal for the day
    let caloriesGoal: Double
    
    /// Teh exercise minutes
    let exerciseMinutes: Double
    
    /// The execise time goal
    let exerciseMinutesGoal: Double
    
    /// Create an aempty activity for the date
    /// - Parameter date: Activity Day
    /// - Returns: Returns an empty activity
    static func empty(_ date: Date) -> DailyActivity {
        DailyActivity(
            date: date,
            steps: 0,
            stepsGoal: 0,
            calories: 0,
            caloriesGoal: 0,
            exerciseMinutes: 0,
            exerciseMinutesGoal: 0
        )
    }
}
