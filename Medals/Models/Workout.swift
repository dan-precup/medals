//
//  Workout.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import HealthKit

/// Workout data
struct Workout: Identifiable {
    /// Identifier
    let id: UUID
    
    /// Activity type
    let activityType: HKWorkoutActivityType
    
    /// Start date
    let start: Date
    
    /// End date
    let end: Date
    
    /// Workout duration
    let duration: TimeInterval
    
    /// Calories consumed
    let activeEnergyKcal: Double?
    
    /// Distance in meters
    let distanceMeters: Double?
    
    /// Average heart rate
    var averageHeartRate: Double?
    
    /// Name of the activity type
    var displayName: String { activityType.displayName }
}
