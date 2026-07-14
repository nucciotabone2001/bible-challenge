//
//  BibleChallengeViewModelTests.swift
//  BibleChallengeTests
//

import XCTest
@testable import BibleChallenge

@MainActor
final class BibleChallengeViewModelTests: XCTestCase {

    /// Builds a view model with an in-memory plan/progress and a frozen "now".
    private func makeViewModel(
        lastCompletedDay: Int = 183,
        today: (Int, Int, Int) = (2026, 7, 13)
    ) -> BibleChallengeViewModel {
        let readings = (1...PlanConfiguration.totalDays).map {
            Reading(day: $0, reference: "Reading \($0)")
        }
        let readingRepo = ReadingRepository(readings: readings)
        let progressRepo = InMemoryProgressRepository(progress: Progress(lastCompletedDay: lastCompletedDay))

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        var components = DateComponents()
        components.year = today.0
        components.month = today.1
        components.day = today.2
        let now = calendar.date(from: components)!

        let dateCalculator = DateCalculator(
            calendar: calendar,
            startDate: calendar.date(from: DateComponents(year: 2026, month: 1, day: 1))!
        )

        return BibleChallengeViewModel(
            readingRepository: readingRepo,
            progressRepository: progressRepo,
            dateCalculator: dateCalculator,
            now: { now }
        )
    }

    func testDerivedValuesMatchBriefExample() {
        let viewModel = makeViewModel()
        XCTAssertEqual(viewModel.todayPlanDay, 194)
        XCTAssertEqual(viewModel.lastCompletedDay, 183)
        XCTAssertEqual(viewModel.recoveryDays, 10)
        XCTAssertEqual(viewModel.nextReading?.day, 184)
    }

    func testRecordReadingAdvancesProgress() {
        let viewModel = makeViewModel()
        viewModel.recordReading(daysCompleted: 5)
        XCTAssertEqual(viewModel.lastCompletedDay, 188)
        XCTAssertEqual(viewModel.nextReading?.day, 189)
    }

    func testRecordReadingNeverExceeds365() {
        let viewModel = makeViewModel(lastCompletedDay: 360)
        viewModel.recordReading(daysCompleted: 100)
        XCTAssertEqual(viewModel.lastCompletedDay, 365)
        XCTAssertTrue(viewModel.isPlanComplete)
        XCTAssertNil(viewModel.nextReading)
    }

    func testRecordReadingIgnoresNonPositive() {
        let viewModel = makeViewModel()
        viewModel.recordReading(daysCompleted: 0)
        XCTAssertEqual(viewModel.lastCompletedDay, 183)
    }

    func testCorrectProgressClamps() {
        let viewModel = makeViewModel()
        viewModel.correctProgress(to: 500)
        XCTAssertEqual(viewModel.lastCompletedDay, 365)
        viewModel.correctProgress(to: -10)
        XCTAssertEqual(viewModel.lastCompletedDay, 0)
        viewModel.correctProgress(to: 42)
        XCTAssertEqual(viewModel.lastCompletedDay, 42)
    }

    func testReadingLookupDoesNotMutateProgress() {
        let viewModel = makeViewModel()
        _ = viewModel.reading(for: 300)
        XCTAssertEqual(viewModel.lastCompletedDay, 183)
    }
}
