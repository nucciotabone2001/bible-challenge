//
//  BibleChallengeApp.swift
//  BibleChallenge
//
//  App entry point: main window + menu bar extra.
//

import SwiftUI

@main
struct BibleChallengeApp: App {

    /// A single shared view model backs both the main window and the menu bar so
    /// they always display identical, up-to-date state.
    @StateObject private var viewModel = BibleChallengeViewModel.makeDefault()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(viewModel)
                .frame(minWidth: 420, minHeight: 620)
                .task {
                    // Ask for notification permission and schedule the daily
                    // reminder as soon as the app is ready.
                    await viewModel.setUpNotifications()
                }
        }
        .windowResizability(.contentSize)

        // Menu bar extra: a compact glance + quick actions.
        MenuBarExtra("Bible Challenge", systemImage: "book.closed") {
            MenuBarView()
                .environmentObject(viewModel)
        }
        .menuBarExtraStyle(.window)
    }
}
