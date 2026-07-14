//
//  RecoveryCalculatorTests.swift
//  BibleChallengeTests
//

import XCTest
@testable import BibleChallenge

final class RecoveryCalculatorTests: XCTestCase {

    private let calculator = RecoveryCalculator()

    func testRecoveryFormula() {
        // Brief example: today = 194, completed = 183 -> recovery = 10.
        XCTAssertEqual(
            calculator.recoveryDays(todayPlanDay: 194, lastCompletedDay: 183),
            10
        )
    }

    func testRecoveryIsNeverNegative() {
        // Ahead of schedule -> recovery clamps to 0.
        XCTAssertEqual(
            calculator.recoveryDays(todayPlanDay: 100, lastCompletedDay: 120),
            0
        )
        // Exactly on schedule (completed yesterday) -> 0.
        XCTAssertEqual(
            calculator.recoveryDays(todayPlanDay: 100, lastCompletedDay: 99),
            0
        )
    }

    func testCompletionPercent() {
        XCTAssertEqual(calculator.completionPercent(lastCompletedDay: 0), 0, accuracy: 0.0001)
        XCTAssertEqual(calculator.completionPercent(lastCompletedDay: 365), 100, accuracy: 0.0001)
        XCTAssertEqual(
            calculator.completionPercent(lastCompletedDay: 183),
            183.0 / 365.0 * 100,
            accuracy: 0.0001
        )
    }

    func testCalendarDaysToRecover() {
        XCTAssertEqual(calculator.calendarDaysToRecover(recoveryDays: 10, pace: 1), 10)
        XCTAssertEqual(calculator.calendarDaysToRecover(recoveryDays: 10, pace: 2), 5)
        XCTAssertEqual(calculator.calendarDaysToRecover(recoveryDays: 10, pace: 3), 4)
        // Already recovered.
        XCTAssertEqual(calculator.calendarDaysToRecover(recoveryDays: 0, pace: 2), 0)
        // Impossible pace.
        XCTAssertNil(calculator.calendarDaysToRecover(recoveryDays: 10, pace: 0))
    }

    func testEstimatedRecoveryDate() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        var components = DateComponents()
        components.year = 2026
        components.month = 7
        components.day = 13
        let today = calendar.date(from: components)!

        let date = calculator.estimatedRecoveryDate(
            recoveryDays: 10,
            pace: 2,
            from: today,
            calendar: calendar
        )
        // 10 / 2 = 5 days later -> July 18, 2026.
        let expected = calendar.date(byAdding: .day, value: 5, to: calendar.startOfDay(for: today))
        XCTAssertEqual(date, expected)
    }
}
