//
//  Progress.swift
//  BibleChallenge
//
//  The user's persisted reading progress.
//

import Foundation

/// The user's progress through the plan.
///
/// This is the exact shape persisted to `progress.json`:
/// ```json
/// { "lastCompletedDay": 183 }
/// ```
struct Progress: Codable, Equatable {
    /// The highest plan day the user has fully completed.
    ///
    /// `0` means nothing has been read yet; `365` means the whole Bible is done.
    /// The value is always clamped to the valid range `0...totalDays`.
    var lastCompletedDay: Int

    /// A fresh progress value with nothing completed.
    static let empty = Progress(lastCompletedDay: 0)

    /// The default progress used the very first time the app launches, matching
    /// the value specified in the project brief (`progress.json` example).
    static let initialDefault = Progress(lastCompletedDay: 183)

    /// Total number of days in the plan.
    static let totalDays = PlanConfiguration.totalDays

    /// Clamps `lastCompletedDay` into the valid `0...totalDays` range in place.
    mutating func clamp() {
        lastCompletedDay = min(max(lastCompletedDay, 0), Progress.totalDays)
    }

    /// `true` once the entire plan has been completed.
    var isComplete: Bool { lastCompletedDay >= Progress.totalDays }
}
