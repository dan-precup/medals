//
//  Medal.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import Foundation

enum MedalCategory: Int, CaseIterable {
    case personalRecords, virtualRaces
    
    var title: String {
        switch self {
        case .personalRecords:
            "Personal Records"
        case .virtualRaces:
            "Virtual Races"
        }
    }
    
    var needsCount: Bool {
        switch self {
        case .personalRecords:
            true
        case .virtualRaces:
            false
        }
    }
}

enum MedalType: Int, CaseIterable {
    case longestRun, highestElevation, fastest5K, tenK, halfMarathon, marathon, virtualHalfMarathonRace, tokyoHakoneEkiden2020, virtual10kRace, hakoneEkiden, mizunoSingaporeEkiden2015, virtual5KRace, virtualMarathonRace
    
    var name: String {
        switch self {
        case .longestRun:
            "Longest Run"
        case .highestElevation:
            "Highest Elevation"
        case .fastest5K:
            "Fastest 5K"
        case .tenK:
            "10 K"
        case .halfMarathon:
            "Half Marathon"
        case .marathon:
            "Marathon"
        case .virtualHalfMarathonRace:
            "Virtual Half Marathon Race"
        case .tokyoHakoneEkiden2020:
            "Tokio-Hakone Ekiden 2020"
        case .virtual10kRace:
            "Virtual 10K Race"
        case .hakoneEkiden:
            "Hakone Ekiden"
        case .mizunoSingaporeEkiden2015:
            "Mizuno Singapore Ekiden 2015"
        case .virtual5KRace:
            "Virtual 5K Race"
        case .virtualMarathonRace:
            "Virtual Marathon Race"
        }
    }
    
    var imageName: String {
        switch self {
        case .longestRun:
            "longest_run"
        case .highestElevation:
            "highest_elevation"
        case .fastest5K:
            "fastest_5k"
        case .tenK:
            "fastest_10k"
        case .halfMarathon:
            "fastest_half_marathon"
        case .marathon:
            "fastest_marathon"
        case .virtualHalfMarathonRace:
            "virtual_half_marathon_race"
        case .tokyoHakoneEkiden2020:
            "tokyo-hakone-ekiden-2020"
        case .virtual10kRace:
            "virtual_10k_race"
        case .hakoneEkiden:
            "hakone_ekiden"
        case .mizunoSingaporeEkiden2015:
            "mizuno_singapore_ekiden"
        case .virtual5KRace:
            "virtual_5k_race"
        case .virtualMarathonRace:
            "virtual_marathon_race"
        }
    }
    
    var category: MedalCategory {
        switch self {
        case .longestRun,
                .highestElevation,
                .fastest5K,
                .tenK,
                .halfMarathon,
                .marathon:
                .personalRecords
        case .virtualHalfMarathonRace,
                .tokyoHakoneEkiden2020,
                .virtual10kRace,
                .hakoneEkiden,
                .mizunoSingaporeEkiden2015,
                .virtual5KRace,
                .virtualMarathonRace:
                .virtualRaces
        }
    }
    
    var dataType: MedalDataType {
        switch self {
            case .longestRun:
                .time
            case .highestElevation:
                .time
            case .fastest5K:
                .time
            case .tenK:
                .time
            case .halfMarathon:
                .time
            case .marathon:
                .time
            case .virtualHalfMarathonRace:
                .time
            case .tokyoHakoneEkiden2020:
                .time
            case .virtual10kRace:
                .time
            case .hakoneEkiden:
                .time
            case .mizunoSingaporeEkiden2015:
                .time
            case .virtual5KRace:
                .time
            case .virtualMarathonRace:
                .time
        }
    }
}

enum MedalDataType {
    case time, height
}

struct Medal {
    let type: MedalType
    let value: Double
}

extension Medal {
    static let mock = [
        Medal(type: .longestRun, value: 20000),
        Medal(type: .highestElevation, value: 2530),
        Medal(type: .fastest5K, value: 1500),
        Medal(type: .tenK, value: 3600),
        Medal(type: .halfMarathon, value: 9000),
        Medal(type: .marathon, value: 18000),
        Medal(type: .virtualHalfMarathonRace, value: 9000),
        Medal(type: .tokyoHakoneEkiden2020, value: 20000),
        Medal(type: .virtual10kRace, value: 3600),
        Medal(type: .hakoneEkiden, value: 20000),
        Medal(type: .mizunoSingaporeEkiden2015, value: 20000),
        Medal(type: .virtual5KRace, value: 1800),
        Medal(type: .virtualMarathonRace, value: 18000),
        
    ]
}
