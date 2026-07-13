//
//  ReadingRepository.swift
//  BibleChallenge
//
//  Loads and parses the bundled reading-plan CSV.
//

import Foundation

/// Abstraction over the source of reading-plan data so the view model can be
/// unit-tested against an in-memory implementation.
protocol ReadingRepositoryProtocol {
    /// All readings in the plan, ordered by day (1...365).
    var readings: [Reading] { get }

    /// The reading for a specific plan day, or `nil` if out of range.
    func reading(for day: Int) -> Reading?
}

/// Loads the reading plan from the bundled `bible-plan.csv` resource.
///
/// The CSV has a header row (`day,reading`) followed by one row per day.
/// Parsing is intentionally forgiving: blank lines are skipped and surrounding
/// whitespace is trimmed.
final class ReadingRepository: ReadingRepositoryProtocol {

    /// Cached, parsed readings ordered by day.
    let readings: [Reading]

    /// Fast lookup from plan day to its reading.
    private let readingsByDay: [Int: Reading]

    /// Errors that can occur while loading the plan.
    enum LoadError: Error, LocalizedError {
        case resourceMissing
        case unreadable(Error)

        var errorDescription: String? {
            switch self {
            case .resourceMissing:
                return "The reading plan file (bible-plan.csv) is missing from the app bundle."
            case .unreadable(let error):
                return "The reading plan could not be read: \(error.localizedDescription)"
            }
        }
    }

    /// Creates a repository by loading from the given bundle.
    ///
    /// - Parameter bundle: Bundle that contains `bible-plan.csv`. Defaults to the
    ///   main app bundle; tests can inject their own bundle.
    init(bundle: Bundle = .main) throws {
        let readings = try Self.loadReadings(from: bundle)
        self.readings = readings
        self.readingsByDay = Dictionary(uniqueKeysWithValues: readings.map { ($0.day, $0) })
    }

    /// Creates a repository directly from an in-memory list (used by tests).
    init(readings: [Reading]) {
        let sorted = readings.sorted { $0.day < $1.day }
        self.readings = sorted
        self.readingsByDay = Dictionary(uniqueKeysWithValues: sorted.map { ($0.day, $0) })
    }

    func reading(for day: Int) -> Reading? {
        readingsByDay[day]
    }

    // MARK: - CSV Loading

    private static func loadReadings(from bundle: Bundle) throws -> [Reading] {
        guard let url = bundle.url(
            forResource: PlanConfiguration.planResourceName,
            withExtension: PlanConfiguration.planResourceExtension
        ) else {
            throw LoadError.resourceMissing
        }

        let contents: String
        do {
            contents = try String(contentsOf: url, encoding: .utf8)
        } catch {
            throw LoadError.unreadable(error)
        }

        return parse(csv: contents)
    }

    /// Parses raw CSV text into an ordered array of `Reading`.
    ///
    /// Exposed with `internal` access so it can be unit-tested directly.
    static func parse(csv: String) -> [Reading] {
        var results: [Reading] = []

        let lines = csv.split(whereSeparator: \.isNewline)
        for (index, rawLine) in lines.enumerated() {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }

            // Skip a header row such as "day,reading".
            if index == 0, line.lowercased().hasPrefix("day,") { continue }

            // Only split on the first comma so references containing commas survive.
            guard let commaIndex = line.firstIndex(of: ",") else { continue }
            let dayPart = line[..<commaIndex].trimmingCharacters(in: .whitespaces)
            let referencePart = line[line.index(after: commaIndex)...]
                .trimmingCharacters(in: .whitespaces)

            guard let day = Int(dayPart), !referencePart.isEmpty else { continue }
            results.append(Reading(day: day, reference: referencePart))
        }

        return results.sorted { $0.day < $1.day }
    }
}
