//
//  ProgressRepository.swift
//  BibleChallenge
//
//  Persists the user's progress as JSON inside Application Support.
//

import Foundation

/// Abstraction over progress persistence so the view model can be unit-tested.
protocol ProgressRepositoryProtocol {
    /// Loads the persisted progress, creating a default file on first launch.
    func load() -> Progress

    /// Persists the given progress (clamped to the valid range).
    func save(_ progress: Progress)
}

/// Reads and writes `progress.json` inside the app's Application Support folder.
///
/// On the very first launch (no file yet) it seeds the file with the project's
/// documented default of `lastCompletedDay = 183`.
final class ProgressRepository: ProgressRepositoryProtocol {

    private let fileManager: FileManager
    private let fileURL: URL
    private let defaultProgress: Progress

    /// - Parameters:
    ///   - fileManager: Injectable file manager (tests use a temp directory).
    ///   - directoryURL: Directory to store `progress.json`. Defaults to
    ///     `~/Library/Application Support/BibleChallenge`.
    ///   - defaultProgress: Value seeded on first launch.
    init(
        fileManager: FileManager = .default,
        directoryURL: URL? = nil,
        defaultProgress: Progress = .initialDefault
    ) {
        self.fileManager = fileManager
        self.defaultProgress = defaultProgress

        let directory = directoryURL ?? Self.defaultDirectory(using: fileManager)
        self.fileURL = directory.appendingPathComponent(PlanConfiguration.progressFileName)

        // Ensure the containing directory exists up front.
        try? fileManager.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
    }

    /// The default Application Support directory for this app.
    static func defaultDirectory(using fileManager: FileManager) -> URL {
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        return base.appendingPathComponent(PlanConfiguration.applicationSupportFolderName, isDirectory: true)
    }

    func load() -> Progress {
        guard fileManager.fileExists(atPath: fileURL.path) else {
            // First launch: seed and persist the documented default.
            save(defaultProgress)
            return defaultProgress
        }

        do {
            let data = try Data(contentsOf: fileURL)
            var progress = try JSONDecoder().decode(Progress.self, from: data)
            progress.clamp()
            return progress
        } catch {
            // Corrupt or unreadable file: fall back to a safe default rather than crash.
            return defaultProgress
        }
    }

    func save(_ progress: Progress) {
        var clamped = progress
        clamped.clamp()

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        do {
            let data = try encoder.encode(clamped)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            // Persistence failures are non-fatal for the running session; the
            // in-memory value remains correct and we simply log for diagnostics.
            #if DEBUG
            print("ProgressRepository: failed to save progress – \(error)")
            #endif
        }
    }
}
