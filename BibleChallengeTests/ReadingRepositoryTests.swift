//
//  ReadingRepositoryTests.swift
//  BibleChallengeTests
//

import XCTest
@testable import BibleChallenge

final class ReadingRepositoryTests: XCTestCase {

    func testParseSkipsHeaderAndBlankLines() {
        let csv = """
        day,reading
        1,Genesis 1–3

        2,Genesis 4–6
        """
        let readings = ReadingRepository.parse(csv: csv)
        XCTAssertEqual(readings.count, 2)
        XCTAssertEqual(readings[0], Reading(day: 1, reference: "Genesis 1–3"))
        XCTAssertEqual(readings[1], Reading(day: 2, reference: "Genesis 4–6"))
    }

    func testParseKeepsCommasInReference() {
        let csv = "day,reading\n7,Genesis 12, 13"
        let readings = ReadingRepository.parse(csv: csv)
        XCTAssertEqual(readings.first?.reference, "Genesis 12, 13")
    }

    func testParseSortsByDay() {
        let csv = "day,reading\n3,C\n1,A\n2,B"
        let readings = ReadingRepository.parse(csv: csv)
        XCTAssertEqual(readings.map(\.day), [1, 2, 3])
    }

    func testInMemoryLookup() {
        let repo = ReadingRepository(readings: [
            Reading(day: 1, reference: "A"),
            Reading(day: 2, reference: "B"),
        ])
        XCTAssertEqual(repo.reading(for: 2)?.reference, "B")
        XCTAssertNil(repo.reading(for: 99))
    }
}
