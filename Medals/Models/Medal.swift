//
//  Medal.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import Foundation

/// Puts meds into 2 categories, either personal records or virutal rances
enum MedalCategory: Int, CaseIterable {
    case personalRecords, virtualRaces
    
    /// GIves a name to the category
    var title: String {
        switch self {
        case .personalRecords:
            "Personal Records"
        case .virtualRaces:
            "Virtual Races"
        }
    }
    
    /// Tracks wheather the category needs a count ie: 4/6 medals
    var needsCount: Bool {
        switch self {
        case .personalRecords:
            true
        case .virtualRaces:
            false
        }
    }
}

/// The medal types
enum MedalType: Int, CaseIterable {
    case longestRun, highestElevation, fastest5K, tenK, halfMarathon, marathon, virtualHalfMarathonRace, tokyoHakoneEkiden2020, virtual10kRace, hakoneEkiden, mizunoSingaporeEkiden2015, virtual5KRace, virtualMarathonRace
    
    /// Medal Name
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
    
    /// Medal image name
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
    
    /// The category each medal belongs to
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
    
    /// Each medal has a different value type, ie: `.longestRun`'s value is measured in `.time` while `.highestElevation` is measured in `.height`
    var dataType: MedalDataType {
        switch self {
            case .longestRun:
                .time
            case .highestElevation:
                .height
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

/// The data type for each medal
enum MedalDataType {
    /// Value measured in seconds.
    case time
    /// Value measured in feet.
    case height
}

/// The user medal data, contains information about the medal and user relative data - date aquired, the value for that specific data type
struct Medal {
    /// Date the medal was earned.
    let date: Date
    /// The medal type.
    let type: MedalType
    /// The value for the medal's `dataType`.
    let value: Double
}
