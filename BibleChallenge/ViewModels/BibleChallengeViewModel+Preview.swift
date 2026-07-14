//
//  BibleChallengeViewModel+Preview.swift
//  BibleChallenge
//
//  A deterministic, in-memory view model for SwiftUI previews.
//

import Foundation

extension BibleChallengeViewModel {

    /// A ready-made view model backed by an in-memory plan and progress, so
    /// SwiftUI previews render without touching disk, notifications, or the CSV.
    static var previewValue: BibleChallengeViewModel {
        let readings = (1...PlanConfiguration.totalDays).map {
            Reading(day: $0, reference: "Sample Book \($0)")
        }
        let readingRepo = ReadingRepository(readings: readings)
        let progressRepo = InMemoryProgressRepository(progress: Progress(lastCompletedDay: 183))

        // Freeze "now" to July 13, 2026 so preview numbers are stable.
        var components = DateComponents()
        components.year = 2026
        components.month = 7
        components.day = 13
        let frozenNow = Calendar.current.date(from: components) ?? Date()

        return BibleChallengeViewModel(
            readingRepository: readingRepo,
            progressRepository: progressRepo,
            now: { frozenNow }
        )
    }
}

/// Simple in-memory progress store for previews and tests.
final class InMemoryProgressRepository: ProgressRepositoryProtocol {
    private var progress: Progress

    init(progress: Progress = .initialDefault) {
        self.progress = progress
    }

    func load() -> Progress { progress }

    func save(_ progress: Progress) {
        var clamped = progress
        clamped.clamp()
        self.progress = clamped
    }
}
