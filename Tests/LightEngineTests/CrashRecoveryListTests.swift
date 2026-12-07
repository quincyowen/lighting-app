import XCTest
@testable import LightEngine

final class CrashRecoveryListTests: XCTestCase {
    let now = 1_000_000.0

    func testFiltersAndSorts() {
        let files = [
            AutosaveFile(path: "b", modified: now - 100, bytes: 10),
            AutosaveFile(path: "a", modified: now - 100, bytes: 10),
            AutosaveFile(path: "new", modified: now - 10, bytes: 10),
            AutosaveFile(path: "empty", modified: now - 5, bytes: 0),
            AutosaveFile(path: "stale", modified: now - 8 * 86400, bytes: 10),
        ]
        XCTAssertEqual(CrashRecoveryList.offers(autosaves: files, savedShowModified: nil, cleanExit: false, now: now, maxAgeDays: 7).map { $0.path }, ["new", "a", "b"])
        XCTAssertEqual(CrashRecoveryList.offers(autosaves: files, savedShowModified: now - 50, cleanExit: false, now: now, maxAgeDays: 7).map { $0.path }, ["new"])
        XCTAssertEqual(CrashRecoveryList.offers(autosaves: files, savedShowModified: now - 10.5, cleanExit: false, now: now, maxAgeDays: 7).map { $0.path }, [])
    }

    func testCleanExitAndLimit() {
        let many = (0..<8).map { AutosaveFile(path: "f\($0)", modified: now - Double($0), bytes: 1) }
        XCTAssertEqual(CrashRecoveryList.offers(autosaves: many, savedShowModified: nil, cleanExit: true, now: now, maxAgeDays: 7), [])
        XCTAssertEqual(CrashRecoveryList.offers(autosaves: many, savedShowModified: nil, cleanExit: false, now: now, maxAgeDays: 7).map { $0.path }, ["f0", "f1", "f2", "f3", "f4"])
    }
}
