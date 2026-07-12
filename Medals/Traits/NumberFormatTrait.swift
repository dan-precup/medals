//
//  NumberFormatTrait.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import Foundation

/// Shared number and duration formatting helpers.
protocol NumberFormatTrait {
    /// Formats a number with an optional decimal precision and trailing suffix.
    /// - Parameters:
    ///   - value: The number to format.
    ///   - decimals: Fractional digits to display. Defaults to `0`.
    ///   - suffix: Text appended after the number. Defaults to an empty string.
    /// - Returns: The formatted string.
    func formatNumber(_ value: Double, decimals: Int, suffix: String) -> String
    /// Formats a duration expressed in seconds as `HH:mm`.
    /// - Parameter seconds: Duration in seconds.
    /// - Returns: The formatted duration string.
    func formatMinutes(_ seconds: Double) -> String
    /// Formats a calorie value with a `" cal"` suffix.
    /// - Parameter value: The calorie count.
    /// - Returns: The formatted string.
    func formatCalories(_ value: Double) -> String
}

extension NumberFormatTrait {

    func formatNumber(_ value: Double, decimals: Int = 0, suffix: String = "") -> String {
        value.formatted(.number.precision(.fractionLength(0))) + suffix
    }

    func formatMinutes(_ seconds: Double) -> String {
        Duration.seconds(seconds).formatted(.time(pattern: .hourMinute(padHourToLength: 2)))
    }

    func formatCalories(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0))) + " cal"
    }

}
