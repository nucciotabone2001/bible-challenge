//
//  ReadTodayView.swift
//  BibleChallenge
//
//  Sheet: "How many days did you complete today?"
//

import SwiftUI

/// Prompts for the number of plan days completed today and advances progress.
///
/// The value defaults to 1, accepts any positive integer, and can never push
/// `lastCompletedDay` beyond 365 (the view model clamps).
struct ReadTodayView: View {
    @EnvironmentObject private var viewModel: BibleChallengeViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var daysCompleted = 1

    /// Days remaining that can still be recorded (so we never exceed 365).
    private var maxSelectable: Int {
        max(1, viewModel.totalDays - viewModel.lastCompletedDay)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Read Today")
                .font(.largeTitle.bold())

            Text("How many days did you complete today?")
                .font(.title3)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Stepper(value: $daysCompleted, in: 1...maxSelectable) {
                    Text("\(daysCompleted) day\(daysCompleted == 1 ? "" : "s")")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .monospacedDigit()
                }
            }

            if let next = viewModel.nextReading {
                Text("Starting at Day \(next.day) — \(next.reference)")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            HStack {
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Save") {
                    viewModel.recordReading(daysCompleted: daysCompleted)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(28)
        .frame(width: 420, height: 320)
        .onAppear {
            // Keep the default within the allowed range.
            daysCompleted = min(daysCompleted, maxSelectable)
        }
    }
}

#Preview {
    ReadTodayView()
        .environmentObject(BibleChallengeViewModel.previewValue)
}
