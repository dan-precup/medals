//
//  HKWorkoutActivityType+Extension.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import Foundation
import HealthKit

/// Create a title/image based on activity types
extension HKWorkoutActivityType {
    
    /// Human-readable name for the activity type.
    var displayName: String{
        switch self {
        
        // Walking, running, hiking
        case .walking:
            "Walking"
        case .running:
            "Running"
        case .hiking:
            "Hiking"
        case .stairClimbing:
            "Stairs"
        case .stepTraining:
            "Step training"
            
        // Cycling
        case .cycling:
            "Cycling"
        case .handCycling:
            "Hand cycling"
            
        // Swimming and water
        case .swimming:
            "Swimming"
        case .waterFitness:
            "Water fitness"
        case .waterPolo:
            "Water polo"
        case .waterSports:
            "Water sports"
        case .surfingSports:
            "Surfing"
        case .paddleSports:
            "Paddling"
        case .rowing:
            "Rowing"
        case .sailing:
            "Sailing"
            
        // Strength, functional, cardio machines
        case .traditionalStrengthTraining:
            "Strength"
        case .functionalStrengthTraining:
            "Functional training"
        case .highIntensityIntervalTraining:
            "HIIT"
        case .coreTraining:
            "Core training"
        case .crossTraining:
            "Cross training"
        case .mixedCardio:
            "Mixed cardio"
        case .jumpRope:
            "Jump rope"
        case .elliptical:
            "Elliptical"
            
        // Mind and body
        case .yoga:
            "Yoga"
        case .pilates:
            "Pilates"
        case .barre:
            "Barre"
        case .flexibility:
            "Flexibility"
        case .mindAndBody:
            "Mind & body"
        case .cooldown:
            "Cooldown"
            
        // Racquet sports
        case .tennis:
            "Tennis"
        case .badminton:
            "Badminton"
        case .squash:
            "Squash"
        case .tableTennis:
            "Table tennis"
        case .racquetball:
            "Racquetball"
        case .pickleball:
            "Pickleball"
            
        // Team sports
        case .basketball:
            "Basketball"
        case .soccer:
            "Soccer"
        case .americanFootball:
            "Football"
        case .australianFootball:
            "Aussie rules"
        case .rugby:
            "Rugby"
        case .baseball:
            "Baseball"
        case .softball:
            "Softball"
        case .volleyball:
            "Volleyball"
        case .hockey:
            "Hockey"
        case .lacrosse:
            "Lacrosse"
        case .cricket:
            "Cricket"
        case .handball:
            "Handball"
            
        // Combat and martial arts
        case .boxing:
            "Boxing"
        case .kickboxing:
            "Kickboxing"
        case .martialArts:
            "Martial arts"
        case .taiChi:
            "Tai chi"
        case .wrestling:
            "Wrestling"
        case .fencing:
            "Fencing"
            
        // Winter sports
        case .downhillSkiing:
            "Downhill skiing"
        case .crossCountrySkiing:
            "Cross-country skiing"
        case .snowboarding:
            "Snowboarding"
        case .snowSports:
            "Snow sports"
        case .skatingSports:
            "Skating"
        case .curling:
            "Curling"
            
        // Climbing, gymnastics, dance
        case .climbing:
            "Climbing"
        case .gymnastics:
            "Gymnastics"
        case .dance:
            "Dance"
        case .socialDance:
            "Social dance"
            
        // Target and precision
        case .archery:
            "Archery"
        case .bowling:
            "Bowling"
        case .golf:
            "Golf"
        case .discSports:
            "Disc sports"
        case .equestrianSports:
            "Equestrian"
        case .fishing:
            "Fishing"
        case .hunting:
            "Hunting"
            
        // Recovery
        case .preparationAndRecovery:
            "Recovery"
            
        // Fallback
        case .other:
            "Workout"
        default:
            "Workout"
        }
    }
    
    /// SF Symbol name representing the activity type.
    var symbolName: String {
        switch self {
        
        // Walking, running, hiking
        case .walking:
            "figure.walk"
        case .running:
            "figure.run"
        case .hiking:
            "figure.hiking"
        case .stairClimbing:
            "figure.stairs"
        case .stepTraining:
            "figure.step.training"
            
        // Cycling
        case .cycling:
            "figure.outdoor.cycle"
        case .handCycling:
            "figure.hand.cycling"
            
        // Swimming and water
        case .swimming:
            "figure.pool.swim"
        case .waterFitness:
            "figure.water.fitness"
        case .waterPolo:
            "figure.waterpolo"
        case .waterSports:
            "figure.pool.swim"
        case .surfingSports:
            "figure.surfing"
        case .paddleSports:
            "oar.2.crossed"
        case .rowing:
            "figure.rower"
        case .sailing:
            "sailboat"
            
        // Strength, functional, cardio machines
        case .traditionalStrengthTraining:
            "figure.strengthtraining.traditional"
        case .functionalStrengthTraining:
            "figure.strengthtraining.functional"
        case .highIntensityIntervalTraining:
            "figure.highintensity.intervaltraining"
        case .coreTraining:
            "figure.core.training"
        case .crossTraining:
            "figure.cross.training"
        case .mixedCardio:
            "figure.mixed.cardio"
        case .jumpRope:
            "figure.jumprope"
        case .elliptical:
            "figure.elliptical"
            
        // Mind and body
        case .yoga:
            "figure.yoga"
        case .pilates:
            "figure.pilates"
        case .barre:
            "figure.barre"
        case .flexibility:
            "figure.flexibility"
        case .mindAndBody:
            "figure.mind.and.body"
        case .cooldown:
            "figure.cooldown"
            
        // Racquet sports
        case .tennis:
            "figure.tennis"
        case .badminton:
            "figure.badminton"
        case .squash:
            "figure.squash"
        case .tableTennis:
            "figure.table.tennis"
        case .racquetball:
            "figure.racquetball"
        case .pickleball:
            "figure.pickleball"
            
        // Team sports
        case .basketball:
            "figure.basketball"
        case .soccer:
            "figure.soccer"
        case .americanFootball:
            "figure.american.football"
        case .australianFootball:
            "figure.australian.football"
        case .rugby:
            "figure.rugby"
        case .baseball:
            "figure.baseball"
        case .softball:
            "figure.softball"
        case .volleyball:
            "figure.volleyball"
        case .hockey:
            "figure.hockey"
        case .lacrosse:
            "figure.lacrosse"
        case .cricket:
            "figure.cricket"
        case .handball:
            "figure.handball"
            
        // Combat and martial arts
        case .boxing:
            "figure.boxing"
        case .kickboxing:
            "figure.kickboxing"
        case .martialArts:
            "figure.martial.arts"
        case .taiChi:
            "figure.taichi"
        case .wrestling:
            "figure.wrestling"
        case .fencing:
            "figure.fencing"
            
        // Winter sports
        case .downhillSkiing:
            "figure.skiing.downhill"
        case .crossCountrySkiing:
            "figure.skiing.crosscountry"
        case .snowboarding:
            "figure.snowboarding"
        case .snowSports:
            "snowflake"
        case .skatingSports:
            "figure.skating"
        case .curling:
            "figure.curling"
            
        // Climbing, gymnastics, dance
        case .climbing:
            "figure.climbing"
        case .gymnastics:
            "figure.gymnastics"
        case .dance:
            "figure.dance"
        case .socialDance:
            "figure.socialdance"
            
        // Target and precision
        case .archery:
            "figure.archery"
        case .bowling:
            "figure.bowling"
        case .golf:
            "figure.golf"
        case .discSports:
            "figure.disc.sports"
        case .equestrianSports:
            "figure.equestrian.sports"
        case .fishing:
            "figure.fishing"
        case .hunting:
            "figure.hunting"
            
        // Recovery
        case .preparationAndRecovery:
            "figure.cooldown"
            
        // Fallback
        case .other:
            "figure.mixed.cardio"
        default:
            "figure.mixed.cardio"
        }
    }
}
