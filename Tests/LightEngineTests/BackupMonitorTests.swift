import XCTest
@testable import LightEngine

final class BackupMonitorTests: XCTestCase {
    func testTakeover() {
        var m = BackupMonitor(interval: 0.5, misses: 3)
        XCTAssertEqual(m.state, "waiting")
        XCTAssertFalse(m.tick(at: 100))
        m.heartbeat(at: 1, sequence: 10)
        XCTAssertEqual(m.state, "following")
        XCTAssertFalse(m.tick(at: 2.5))
        m.heartbeat(at: 2.4, sequence: 9)
        XCTAssertTrue(m.tick(at: 2.51))
        XCTAssertEqual(m.state, "takeover")
        XCTAssertFalse(m.tick(at: 3))
        m.heartbeat(at: 3, sequence: 11)
        XCTAssertEqual(m.state, "takeover")
        XCTAssertEqual(m.lastSequence, 10)
    }

    func testResetAndDuplicates() {
        var m = BackupMonitor(interval: 1, misses: 0)
        m.heartbeat(at: 0, sequence: 1)
        m.heartbeat(at: 0.9, sequence: 1)
        XCTAssertTrue(m.tick(at: 1.01))
        m.reset()
        XCTAssertEqual(m.state, "waiting")
        XCTAssertNil(m.lastSequence)
        m.heartbeat(at: 5, sequence: 1)
        XCTAssertEqual(m.lastSequence, 1)
        XCTAssertFalse(m.tick(at: 6))
        XCTAssertTrue(m.tick(at: 6.01))
    }
}
