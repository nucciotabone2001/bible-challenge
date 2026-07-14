//
//  DateCalculatorTests.swift
//  BibleChallengeTests
//

import XCTest
@testable import BibleChallenge

final class DateCalculatorTests: XCTestCase {

    /// A deterministic UTC Gregorian calendar so the tests never depend on the
    /// machine's locale or time zone.
    private var utcCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        return utcCalendar.date(from: components)!
    }

    private func makeCalculator() -> DateCalculator {
        DateCalculator(calendar: utcCalendar, startDate: date(2026, 1, 1))
    }

    func testStartDateIsPlanDayOne() {
        let calculator = makeCalculator()
        XCTAssertEqual(calculator.planDay(for: date(2026, 1, 1)), 1)
    }

    func testJuly13IsPlanDay194() {
        // The brief's worked example: July 13, 2026 -> day 194.
        let calculator = makeCalculator()
        XCTAssertEqual(calculator.planDay(for: date(2026, 7, 13)), 194)
    }

    func testPlanDayIsClampedToRange() {
        let calculator = makeCalculator()
        // Before the plan starts, still day 1.
        XCTAssertEqual(calculator.planDay(for: date(2025, 12, 1)), 1)
        // Far in the future, capped at 365.
        XCTAssertEqual(calculator.planDay(for: date(2030, 1, 1)), 365)
    }

    func testDaysBetween() {
        let calculator = makeCalculator()
        XCTAssertEqual(calculator.daysBetween(date(2026, 1, 1), date(2026, 1, 1)), 0)
        XCTAssertEqual(calculator.daysBetween(date(2026, 1, 1), date(2026, 1, 2)), 1)
        XCTAssertEqual(calculator.daysBetween(date(2026, 1, 1), date(2026, 7, 13)), 193)
    }

    func testDateForPlanDayRoundTrips() {
        let calculator = makeCalculator()
        let planDay = 100
        let date = calculator.date(forPlanDay: planDay)
        XCTAssertEqual(calculator.planDay(for: date), planDay)
    }
}
