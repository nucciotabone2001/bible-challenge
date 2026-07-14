//
//  GoToDayView.swift
//  BibleChallenge
//
//  Sheet: look up the reading for any day (1...365) without changing progress.
//

import SwiftUI

/// Lets the user browse the reading for any plan day. This is read-only — it
/// never mutates the stored progress.
struct GoToDayView: View {
    @EnvironmentObject private var viewModel: BibleChallengeViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var day = 1

    /// The reading for the currently selected day, if any.
    private var reading: Reading? { viewModel.reading(for: day) }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Go to Day")
                .font(.largeTitle.bold())

            Text("View the reading for any day without changing your progress.")
                .font(.callout)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Text("Day")
                    .font(.title3)
                Stepper(value: $day, in: 1...viewModel.totalDays) {
                    Text("\(day)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .monospacedDigit()
                }
            }

            CardContainer {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Day \(day)")
                        .font(.title2.bold())
                    Text(reading?.reference ?? "No reading found for this day.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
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
        .frame(width: 440, height: 360)
        .onAppear {
            // Start on the next reading if possible, else today's plan day.
            day = viewModel.nextReading?.day ?? viewModel.todayPlanDay
        }
    }
}

#Preview {
    GoToDayView()
        .environmentObject(BibleChallengeViewModel.previewValue)
}
