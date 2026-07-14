//
//  CorrectProgressView.swift
//  BibleChallenge
//
//  Sheet: manually set lastCompletedDay (0...365).
//

import SwiftUI

/// Lets the user manually correct `lastCompletedDay` to any value in 0...365.
struct CorrectProgressView: View {
    @EnvironmentObject private var viewModel: BibleChallengeViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var day = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Correct Progress")
                .font(.largeTitle.bold())

            Text("Manually set the last day you completed (0–\(viewModel.totalDays)).")
                .font(.callout)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Text("Completed day")
                    .font(.title3)
                Spacer()
                Stepper(value: $day, in: 0...viewModel.totalDays) {
                    Text("\(day)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .monospacedDigit()
                }
                .fixedSize()
            }

            Slider(
                value: Binding(
                    get: { Double(day) },
                    set: { day = Int($0.rounded()) }
                ),
                in: 0...Double(viewModel.totalDays)
            )

            Spacer(minLength: 0)

            HStack {
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Save") {
                    viewModel.correctProgress(to: day)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(28)
        .frame(width: 440, height: 320)
        .onAppear {
            day = viewModel.lastCompletedDay
        }
    }
}

#Preview {
    CorrectProgressView()
        .environmentObject(BibleChallengeViewModel.previewValue)
}
