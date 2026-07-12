//
//  WorkoutRow.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import SwiftUI
import HealthKit

/// Row showing a single workout's summary details.
struct WorkoutRow: View, NumberFormatTrait {
    private struct Constants {
        static let circleWidth: CGFloat = 50
        static let imageSize: CGFloat = 22
    }
    /// Workout to render.
    let workout: Workout
    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(Color.green)
                    .frame(width: Constants.circleWidth)
                Image(systemName: workout.activityType.symbolName)
                    .font(.system(size: Constants.imageSize))
                    .foregroundStyle(Color.black)
            }
            VStack(alignment: .leading) {
                Text(workout.activityType.displayName).font(.footnote)
                
                
                if let distance = workout.distanceMeters {
                    Text(
                        Measurement(
                            value: distance,
                            unit: UnitLength.meters
                        ).converted(to: .kilometers).formatted()
                    ).font(.title2).bold()
                } else  if let caloriesValue = workout.activeEnergyKcal {
                    Text(formatCalories(caloriesValue)).font(.title2).bold()
                }
                
               
            }
            
            Spacer()
            VStack(alignment: .trailing) {
                if let bpm = workout.averageHeartRate {
                    Text(formatNumber(bpm, suffix: " bpm")).font(.headline)
                }
                Text(formatMinutes(workout.duration)).font(.subheadline)

            }
          
            
        }
        .padding()
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: .radiusLarge))
    }
    
}

#Preview {
    WorkoutRow(workout: Workout(
        id: UUID(),
        activityType: .running,
        start: .now,
        end: .now,
        duration: 145125,
        activeEnergyKcal: 1215,
        distanceMeters: 23652,
        averageHeartRate: 180
    ))
}
