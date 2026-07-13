//
//  BibleChallengeViewModel.swift
//  BibleChallenge
//
//  The single source of truth that drives every view (MVVM).
//

import Foundation
import Combine

/// The app's view model. It owns the reading plan and the user's progress,
/// exposes derived, view-ready values, and funnels every mutation through a few
/// well-defined intents so the rules (clamping, "never exceed 365", recovery
/// math, notification refresh) live in exactly one place.
@MainActor
final class BibleChallengeViewModel: ObservableObject {

    // MARK: - Published state

    /// The user's persisted progress. Views observe this for updates.
    @Published private(set) var progress: Progress

    // MARK: - Dependencies

    private let readingRepository: ReadingRepositoryProtocol
    private let progressRepository: ProgressRepositoryProtocol
    private let dateCalculator: DateCalculator
    private let recoveryCalculator: RecoveryCalculator
    private let notificationManager: NotificationManager?

    /// Injectable "now" so previews/tests are deterministic.
    private let now: () -> Date

    // MARK: - Init

    init(
        readingRepository: ReadingRepositoryProtocol,
        progressRepository: ProgressRepositoryProtocol,
        dateCalculator: DateCalculator = DateCalculator(),
        recoveryCalculator: RecoveryCalculator = RecoveryCalculator(),
        notificationManager: NotificationManager? = nil,
        now: @escaping () -> Date = Date.init
    ) {
        self.readingRepository = readingRepository
        self.progressRepository = progressRepository
        self.dateCalculator = dateCalculator
        self.recoveryCalculator = recoveryCalculator
        self.notificationManager = notificationManager
        self.now = now
        self.progress = progressRepository.load()
    }

    // MARK: - Derived values (read-only, view-ready)

    /// Total number of days in the plan (365).
    var totalDays: Int { PlanConfiguration.totalDays }

    /// The official plan day for today (source of truth = calendar, not progress).
    var todayPlanDay: Int { dateCalculator.planDay(for: now()) }

    /// The last plan day the user has completed.
    var lastCompletedDay: Int { progress.lastCompletedDay }

    /// How many days behind schedule the user is (never negative).
    var recoveryDays: Int {
        recoveryCalculator.recoveryDays(
            todayPlanDay: todayPlanDay,
            lastCompletedDay: lastCompletedDay
        )
    }

    /// Completion percentage, 0...100.
    var completionPercent: Double {
        recoveryCalculator.completionPercent(lastCompletedDay: lastCompletedDay)
    }

    /// Completion fraction, 0...1 (for the progress bar).
    var completionFraction: Double {
        recoveryCalculator.completionFraction(lastCompletedDay: lastCompletedDay)
    }

    /// `true` once every day has been completed.
    var isPlanComplete: Bool { progress.isComplete }

    /// The next reading the user should tackle (the day after `lastCompletedDay`),
    /// or `nil` when the plan is finished.
    var nextReading: Reading? {
        guard !isPlanComplete else { return nil }
        return readingRepository.reading(for: lastCompletedDay + 1)
    }

    /// Look up a reading for an arbitrary plan day (used by "Go to Day").
    func reading(for day: Int) -> Reading? {
        readingRepository.reading(for: day)
    }

    // MARK: - Intents (the only ways to mutate state)

    /// Records that the user completed `count` days of reading today.
    ///
    /// Enforces the core rules: `count` must be positive and the resulting
    /// `lastCompletedDay` is clamped so it can never exceed 365.
    func recordReading(daysCompleted count: Int) {
        guard count > 0 else { return }
        var updated = progress
        updated.lastCompletedDay += count
        commit(updated)
    }

    /// Manually corrects `lastCompletedDay` to an exact value (0...365).
    func correctProgress(to day: Int) {
        commit(Progress(lastCompletedDay: day))
    }

    /// Loads persisted progress again (e.g. after external edits) and refreshes.
    func reload() {
        commit(progressRepository.load())
    }

    // MARK: - Notifications

    /// Requests notification permission and schedules the daily reminder.
    func setUpNotifications() async {
        guard let notificationManager else { return }
        await notificationManager.requestAuthorization()
        refreshNotification()
    }

    // MARK: - Estimated recovery dates (for the Status modal)

    /// Estimated recovery date if the user reads `pace` days of the plan per day.
    func estimatedRecoveryDate(pace: Int) -> Date? {
        recoveryCalculator.estimatedRecoveryDate(
            recoveryDays: recoveryDays,
            pace: pace,
            from: now()
        )
    }

    // MARK: - Private helpers

    /// Clamps, publishes, persists, and refreshes the notification in one place.
    private func commit(_ newProgress: Progress) {
        var clamped = newProgress
        clamped.clamp()
        progress = clamped
        progressRepository.save(clamped)
        refreshNotification()
    }

    /// Rebuilds the daily reminder so it always reflects current progress.
    private func refreshNotification() {
        notificationManager?.scheduleDailyReminder(
            nextReading: nextReading,
            recoveryDays: recoveryDays
        )
    }
}

// MARK: - Convenience factory

extension BibleChallengeViewModel {
    /// Builds the production view model, wiring the real repositories and
    /// services. Falls back to an empty in-memory plan if the CSV is missing so
    /// the app still launches (and surfaces the issue) rather than crashing.
    static func makeDefault() -> BibleChallengeViewModel {
        let readingRepository: ReadingRepositoryProtocol
        do {
            readingRepository = try ReadingRepository()
        } catch {
            #if DEBUG
            print("Failed to load reading plan: \(error)")
            #endif
            readingRepository = ReadingRepository(readings: [])
        }

        return BibleChallengeViewModel(
            readingRepository: readingRepository,
            progressRepository: ProgressRepository(),
            notificationManager: NotificationManager()
        )
    }
}
