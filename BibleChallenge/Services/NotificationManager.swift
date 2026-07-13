//
//  NotificationManager.swift
//  BibleChallenge
//
//  Schedules the daily 08:00 reading reminder via UserNotifications.
//

import Foundation
import UserNotifications

/// Manages the local daily reminder notification.
///
/// A single repeating notification fires every day at 08:00. Because the body
/// text must always reflect the *latest* progress, the notification is
/// re-scheduled (content rebuilt) whenever progress changes.
@MainActor
final class NotificationManager {

    /// Stable identifier so re-scheduling replaces the previous request instead
    /// of stacking duplicates.
    private static let dailyReminderIdentifier = "com.biblechallenge.dailyReminder"

    private let center: UNUserNotificationCenter

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    /// Requests authorization to post alerts, sounds, and badges.
    ///
    /// Safe to call on every launch — the system only prompts the user once.
    func requestAuthorization() async {
        do {
            try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            #if DEBUG
            print("NotificationManager: authorization failed – \(error)")
            #endif
        }
    }

    /// (Re)schedules the daily 08:00 reminder using the current progress so the
    /// message always reflects the latest state.
    ///
    /// - Parameters:
    ///   - nextReading: The next reading the user should tackle (may be `nil`
    ///     when the plan is complete).
    ///   - recoveryDays: Current number of days behind schedule.
    func scheduleDailyReminder(nextReading: Reading?, recoveryDays: Int) {
        // Remove the previous request so content stays fresh.
        center.removePendingNotificationRequests(withIdentifiers: [Self.dailyReminderIdentifier])

        let content = UNMutableNotificationContent()
        content.title = "📖 Bible Challenge"

        if let nextReading {
            content.body = """
            Today read:
            Day \(nextReading.day) — \(nextReading.reference)

            Recovery: \(recoveryDays) day\(recoveryDays == 1 ? "" : "s")
            """
        } else {
            content.body = "🎉 You've completed the entire Bible Challenge!"
        }
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = PlanConfiguration.notificationHour
        dateComponents.minute = PlanConfiguration.notificationMinute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: Self.dailyReminderIdentifier,
            content: content,
            trigger: trigger
        )

        center.add(request) { error in
            #if DEBUG
            if let error {
                print("NotificationManager: failed to schedule – \(error)")
            }
            #endif
        }
    }
}
