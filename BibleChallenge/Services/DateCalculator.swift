//
//  DateCalculator.swift
//  BibleChallenge
//
//  Converts calendar dates to/from plan day numbers.
//

import Foundation

/// Pure date math for the reading plan.
///
/// The plan officially started on January 1st, 2026. "Today" is **not** the
/// source of truth — the official plan day is derived from the number of days
/// elapsed since the start date:
///
///     todayPlanDay = daysBetween(startDate, today) + 1
///
/// All methods are pure and side-effect free, which keeps them trivial to test.
struct DateCalculator {

    /// Calendar used for day arithmetic. Injected so tests are deterministic.
    let calendar: Calendar

    /// The plan's official start date (January 1st, 2026 by default).
    let startDate: Date

    init(
        calendar: Calendar = .current,
        startDate: Date = PlanConfiguration.startDate
    ) {
        self.calendar = calendar
        self.startDate = startDate
    }

    /// Number of whole days between two dates (ignoring the time-of-day).
    func daysBetween(_ from: Date, _ to: Date) -> Int {
        let start = calendar.startOfDay(for: from)
        let end = calendar.startOfDay(for: to)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }

    /// The official plan day for a given date.
    ///
    /// On the start date this returns `1`. The result is clamped to
    /// `1...totalDays` so it never goes below the first day or beyond the last.
    func planDay(for date: Date = Date()) -> Int {
        let elapsed = daysBetween(startDate, date)
        let day = elapsed + 1
        return min(max(day, 1), PlanConfiguration.totalDays)
    }

    /// The calendar date on which a given plan day falls.
    ///
    /// Plan day `1` maps to the start date, day `2` to the next day, and so on.
    func date(forPlanDay day: Int) -> Date {
        calendar.date(byAdding: .day, value: day - 1, to: calendar.startOfDay(for: startDate))
            ?? startDate
    }
}
