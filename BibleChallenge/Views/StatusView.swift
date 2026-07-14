//
//  StatusView.swift
//  BibleChallenge
//
//  Sheet: a detailed status report with estimated recovery dates.
//

import SwiftUI

/// Detailed status: official day, completed day, recovery, completion %, and the
/// estimated recovery dates for reading 1, 2, or 3 days of the plan per day.
struct StatusView: View {
    @EnvironmentObject private var viewModel: BibleChallengeViewModel
    @Environment(\.dismiss) private var dismiss

    /// Shared formatter for recovery dates.
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Status")
                .font(.largeTitle.bold())

            VStack(spacing: 12) {
                metricRow("Official day", "\(viewModel.todayPlanDay) / \(viewModel.totalDays)")
                metricRow("Completed day", "\(viewModel.lastCompletedDay) / \(viewModel.totalDays)")
                metricRow(
                    "Recovery",
                    "\(viewModel.recoveryDays) day\(viewModel.recoveryDays == 1 ? "" : "s")"
                )
                metricRow("Completion", String(format: "%.1f%%", viewModel.completionPercent))
            }

            Divider()

            Text("Estimated recovery date")
                .font(.headline)

            VStack(spacing: 10) {
                recoveryRow(pace: 1)
                recoveryRow(pace: 2)
                recoveryRow(pace: 3)
            }

            Spacer(minLength: 0)

            HStack {
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding(28)
        .frame(width: 460, height: 480)
    }

    // MARK: - Rows

    private func metricRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.title3.weight(.semibold))
                .monospacedDigit()
        }
    }

    /// A single "if you read N/day, you'll recover by <date>" row.
    private func recoveryRow(pace: Int) -> some View {
        HStack {
            Text("\(pace)/day")
                .font(.title3.weight(.semibold))
            Spacer()
            Text(recoveryText(pace: pace))
                .foregroundStyle(.secondary)
        }
    }

    /// Human-readable recovery description for a given pace.
    private func recoveryText(pace: Int) -> String {
        if viewModel.recoveryDays == 0 {
            return "On schedule 🎉"
        }
        guard let date = viewModel.estimatedRecoveryDate(pace: pace) else {
            return "—"
        }
        return Self.dateFormatter.string(from: date)
    }
}

#Preview {
    StatusView()
        .environmentObject(BibleChallengeViewModel.previewValue)
}
