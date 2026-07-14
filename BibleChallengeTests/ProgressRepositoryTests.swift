//
//  ProgressRepositoryTests.swift
//  BibleChallengeTests
//

import XCTest
@testable import BibleChallenge

final class ProgressRepositoryTests: XCTestCase {

    private var tempDirectory: URL!

    override func setUpWithError() throws {
        tempDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: tempDirectory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: tempDirectory)
    }

    private func makeRepository(defaultProgress: Progress = .initialDefault) -> ProgressRepository {
        ProgressRepository(directoryURL: tempDirectory, defaultProgress: defaultProgress)
    }

    func testFirstLaunchSeedsDefault() {
        let repo = makeRepository(defaultProgress: Progress(lastCompletedDay: 183))
        XCTAssertEqual(repo.load().lastCompletedDay, 183)

        // The default file should now exist on disk.
        let fileURL = tempDirectory.appendingPathComponent(PlanConfiguration.progressFileName)
        XCTAssertTrue(FileManager.default.fileExists(atPath: fileURL.path))
    }

    func testSaveThenLoadRoundTrips() {
        let repo = makeRepository()
        repo.save(Progress(lastCompletedDay: 200))
        XCTAssertEqual(repo.load().lastCompletedDay, 200)
    }

    func testSaveClampsAboveMaximum() {
        let repo = makeRepository()
        repo.save(Progress(lastCompletedDay: 500))
        XCTAssertEqual(repo.load().lastCompletedDay, 365)
    }

    func testSaveClampsBelowZero() {
        let repo = makeRepository()
        repo.save(Progress(lastCompletedDay: -5))
        XCTAssertEqual(repo.load().lastCompletedDay, 0)
    }

    func testJSONShapeMatchesSpec() throws {
        let repo = makeRepository()
        repo.save(Progress(lastCompletedDay: 183))
        let fileURL = tempDirectory.appendingPathComponent(PlanConfiguration.progressFileName)
        let data = try Data(contentsOf: fileURL)
        let json = String(data: data, encoding: .utf8) ?? ""
        XCTAssertTrue(json.contains("\"lastCompletedDay\""))
        XCTAssertTrue(json.contains("183"))
    }
}
