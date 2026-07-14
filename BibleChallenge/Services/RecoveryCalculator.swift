//
//  RecoveryCalculator.swift
//  BibleChallenge
//
//  Pure calculations for "recovery" (how far behind schedule the reader is).
//

import Foundation

/// Pure, testable calculations describing how far behind the official schedule
/// the reader is and how long it would take to catch up at a given pace.
///
/// Definitions used throughout the app:
///  - **Official plan day** – the day the plan says you *should* be on today.
///  - **Last completed day** – the last day the reader has actually finished.
///  - **Recovery** – how many days behind schedule the reader is:
///
///        recovery = todayPlanDay - lastCompletedDay - 1   (never negative)
///
///    The `- 1` is because being "on schedule" means having completed
///    *yesterday's* reading (day `todayPlanDay - 1`).
struct RecoveryCalculator {

    /// Number of days the reader is behind schedule, never negative.
    func recoveryDays(todayPlanDay: Int, lastCompletedDay: Int) -> Int {
        max(0, todayPlanDay - lastCompletedDay - 1)
    }

    /// Completion percentage (0...100) based on days completed.
    func completionPercent(lastCompletedDay: Int, totalDays: Int = PlanConfiguration.totalDays) -> Double {
        guard totalDays > 0 else { return 0 }
        let fraction = Double(lastCompletedDay) / Double(totalDays)
        return min(max(fraction, 0), 1) * 100
    }

    /// Completion fraction (0...1) – convenient for `ProgressView`.
    func completionFraction(lastCompletedDay: Int, totalDays: Int = PlanConfiguration.totalDays) -> Double {
        guard totalDays > 0 else { return 0 }
        return min(max(Double(lastCompletedDay) / Double(totalDays), 0), 1)
    }

    /// Number of calendar days required to clear the current backlog at a given
    /// reading pace.
    ///
    /// We model recovery as clearing a fixed backlog of `recoveryDays` readings:
    /// reading `pace` extra days of the plan each day, the backlog is cleared in
    /// `ceil(recoveryDays / pace)` days. A pace of `0` (or fewer) never recovers
    /// and returns `nil`.
    func calendarDaysToRecover(recoveryDays: Int, pace: Int) -> Int? {
        guard recoveryDays > 0 else { return 0 }
        guard pace > 0 else { return nil }
        return Int(ceil(Double(recoveryDays) / Double(pace)))
    }

    /// The estimated calendar date on which the reader would be caught up if
    /// they read `pace` days of the plan per day.
    ///
    /// - Returns: `today` if already on schedule, or `nil` if the pace can never
    ///   clear the backlog.
    func estimatedRecoveryDate(
        recoveryDays: Int,
        pace: Int,
        from today: Date = Date(),
        calendar: Calendar = .current
    ) -> Date? {
        guard let days = calendarDaysToRecover(recoveryDays: recoveryDays, pace: pace) else {
            return nil
        }
        return calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: today))
    }
}
