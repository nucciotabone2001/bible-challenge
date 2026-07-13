//
//  MenuBarView.swift
//  BibleChallenge
//
//  The content shown when the menu bar icon is clicked.
//

import SwiftUI
import AppKit

/// Compact glance shown from the menu bar: today's reading, recovery, and quick
/// actions (Read, Status, Quit).
struct MenuBarView: View {
    @EnvironmentObject private var viewModel: BibleChallengeViewModel

    /// Which quick-action sheet, if any, is presented from the menu bar.
    @State private var sheet: HomeSheet?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("📖 Bible Challenge")
                .font(.headline)

            Divider()

            // Today's reading (the next reading the user should complete).
            VStack(alignment: .leading, spacing: 4) {
                Text("Today's reading")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let next = viewModel.nextReading {
                    Text("Day \(next.day) — \(next.reference)")
                        .font(.body.weight(.semibold))
                } else {
                    Text("🎉 Plan complete!")
                        .font(.body.weight(.semibold))
                }
            }

            // Recovery.
            VStack(alignment: .leading, spacing: 4) {
                Text("Recovery")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(viewModel.recoveryDays) day\(viewModel.recoveryDays == 1 ? "" : "s")")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(viewModel.recoveryDays > 0 ? .orange : .green)
            }

            Divider()

            // Quick actions.
            Button {
                sheet = .readToday
            } label: {
                Label("Read", systemImage: "book.fill")
            }
            .disabled(viewModel.isPlanComplete)

            Button {
                sheet = .status
            } label: {
                Label("Status", systemImage: "chart.pie")
            }

            Divider()

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Label("Quit", systemImage: "power")
            }
            .keyboardShortcut("q")
        }
        .padding(16)
        .frame(width: 260)
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .readToday:
                ReadTodayView().environmentObject(viewModel)
            case .status:
                StatusView().environmentObject(viewModel)
            default:
                EmptyView()
            }
        }
    }
}

#Preview {
    MenuBarView()
        .environmentObject(BibleChallengeViewModel.previewValue)
}
