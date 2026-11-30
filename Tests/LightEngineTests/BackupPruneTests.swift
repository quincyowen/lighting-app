import XCTest
@testable import LightEngine

final class BackupPruneTests: XCTestCase {
    private let now = 10.0 * 86400
    private var backups: [String: Double] {
        ["a": now - 100, "b": now - 200, "c": now - 90_000, "d": now - 90_500, "e": now - 5 * 86400 - 1, "f": now - 20 * 86400]
    }

    func testNewestPlusDaily() {
        XCTAssertEqual(BackupPrune.toDelete(backups, keepNewest: 1, keepDays: 7, now: now), ["b", "d", "f"])
        XCTAssertEqual(BackupPrune.toDelete(backups, keepNewest: 3, keepDays: 1, now: now), ["d", "e", "f"])
    }

    func testEdges() {
        XCTAssertEqual(BackupPrune.toDelete(backups, keepNewest: 0, keepDays: 0, now: now), ["a", "b", "c", "d", "e", "f"])
        XCTAssertEqual(BackupPrune.toDelete(backups, keepNewest: 10, keepDays: 0, now: now), [])
        XCTAssertEqual(BackupPrune.toDelete(["x": 5, "w": 5], keepNewest: 1, keepDays: 0, now: 10), ["x"])
        XCTAssertEqual(BackupPrune.toDelete([:], keepNewest: 1, keepDays: 1, now: 10), [])
    }
}
