//
//  HomeView.swift
//  BibleChallenge
//
//  The main window: title, stats, next reading, progress bar, and the four
//  primary actions.
//

import SwiftUI

/// Identifies which modal sheet is currently presented from the home screen.
enum HomeSheet: Identifiable {
    case readToday
    case status
    case goToDay
    case correctProgress

    var id: Int { hashValue }
}

struct HomeView: View {
    @EnvironmentObject private var viewModel: BibleChallengeViewModel
    @State private var activeSheet: HomeSheet?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                if viewModel.isPlanComplete {
                    completionCard
                } else {
                    statsGrid
                    nextReadingCard
                }

                progressCard
                actionButtons
            }
            .padding(24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("Bible Challenge")
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .readToday:
                ReadTodayView().environmentObject(viewModel)
            case .status:
                StatusView().environmentObject(viewModel)
            case .goToDay:
                GoToDayView().environmentObject(viewModel)
            case .correctProgress:
                CorrectProgressView().environmentObject(viewModel)
            }
        }
    }

    // MARK: - Sections

    private var header: some View {
        Text("📖 Bible Challenge")
            .font(.system(size: 40, weight: .bold, design: .rounded))
            .padding(.bottom, 4)
    }

    /// Today's official plan day, completed days, and recovery – as three cards.
    private var statsGrid: some View {
        VStack(spacing: 16) {
            CardContainer {
                StatRow(
                    title: "Plan today",
                    value: "\(viewModel.todayPlanDay) / \(viewModel.totalDays)",
                    systemImage: "calendar"
                )
            }
            CardContainer {
                StatRow(
                    title: "Completed",
                    value: "\(viewModel.lastCompletedDay) / \(viewModel.totalDays)",
                    systemImage: "checkmark.circle"
                )
            }
            CardContainer {
                StatRow(
                    title: "Recovery",
                    value: "\(viewModel.recoveryDays) day\(viewModel.recoveryDays == 1 ? "" : "s")",
                    systemImage: "arrow.uturn.backward",
                    valueColor: viewModel.recoveryDays > 0 ? .orange : .green
                )
            }
        }
    }

    /// The always-visible "next reading" card.
    private var nextReadingCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 8) {
                Label("Next reading", systemImage: "book")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                if let next = viewModel.nextReading {
                    Text("Day \(next.day)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                    Text(next.reference)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                } else {
                    Text("No reading — plan complete.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    /// Progress bar + percentage.
    private var progressCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 12) {
                Label("Progress", systemImage: "chart.bar")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                ProgressView(value: viewModel.completionFraction)
                    .progressViewStyle(.linear)

                Text(String(format: "%.1f%% complete", viewModel.completionPercent))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    /// Celebratory card shown when every day is done.
    private var completionCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 8) {
                Text("🎉 Congratulations!")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                Text("You completed the entire Bible Challenge.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
        }
    }

    /// The four primary actions.
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                activeSheet = .readToday
            } label: {
                Label("Read Today", systemImage: "book.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(viewModel.isPlanComplete)

            HStack(spacing: 12) {
                Button {
                    activeSheet = .status
                } label: {
                    Label("Status", systemImage: "chart.pie")
                        .frame(maxWidth: .infinity)
                }
                Button {
                    activeSheet = .goToDay
                } label: {
                    Label("Go to Day", systemImage: "magnifyingglass")
                        .frame(maxWidth: .infinity)
                }
            }
            .controlSize(.large)

            Button {
                activeSheet = .correctProgress
            } label: {
                Label("Correct Progress", systemImage: "slider.horizontal.3")
                    .frame(maxWidth: .infinity)
            }
            .controlSize(.large)
        }
        .buttonStyle(.bordered)
        .padding(.top, 4)
    }
}

#Preview {
    HomeView()
        .environmentObject(BibleChallengeViewModel.previewValue)
}
