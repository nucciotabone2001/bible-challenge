//
//  PlanConfiguration.swift
//  BibleChallenge
//
//  Shared, immutable configuration for the reading plan.
//

import Foundation

/// Central, immutable configuration values for the reading plan.
///
/// Keeping these constants in one place avoids "magic numbers" scattered across
/// the code base and makes the plan easy to re-target in the future.
enum PlanConfiguration {
    /// Total number of days in the plan.
    static let totalDays = 365

    /// The official start date of the plan: January 1st, 2026 (local time).
    ///
    /// This is the source of truth for computing today's official plan day.
    static var startDate: Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 1
        components.day = 1
        // Use the current calendar so day math matches the user's locale/timezone.
        return Calendar.current.date(from: components) ?? Date()
    }

    /// The hour of day (24h) at which the daily reminder notification fires.
    static let notificationHour = 8

    /// The minute of the hour at which the daily reminder notification fires.
    static let notificationMinute = 0

    /// File name of the bundled reading-plan CSV.
    static let planResourceName = "bible-plan"
    static let planResourceExtension = "csv"

    /// File name used to persist progress inside Application Support.
    static let progressFileName = "progress.json"

    /// Sub-directory (under Application Support) that holds this app's data.
    static let applicationSupportFolderName = "BibleChallenge"
}
