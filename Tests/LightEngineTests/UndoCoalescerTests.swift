import XCTest
@testable import LightEngine

final class UndoCoalescerTests: XCTestCase {
    func testDragMerges() {
        var u = UndoCoalescer()
        XCTAssertTrue(u.shouldRecord(key: "fader:1", time: 0))
        XCTAssertFalse(u.shouldRecord(key: "fader:1", time: 0.5))
        XCTAssertFalse(u.shouldRecord(key: "fader:1", time: 1.25))
        XCTAssertTrue(u.shouldRecord(key: "fader:1", time: 2.1))
        XCTAssertTrue(u.shouldRecord(key: "fader:2", time: 2.2))
        XCTAssertTrue(u.shouldRecord(key: "fader:2", time: 2.0))
    }

    func testMaxSpanAndBreak() {
        var u = UndoCoalescer(window: 1, maxSpan: 3)
        XCTAssertTrue(u.shouldRecord(key: "name", time: 10))
        XCTAssertFalse(u.shouldRecord(key: "name", time: 11))
        XCTAssertFalse(u.shouldRecord(key: "name", time: 12))
        XCTAssertFalse(u.shouldRecord(key: "name", time: 13))
        XCTAssertTrue(u.shouldRecord(key: "name", time: 13.5))
        XCTAssertFalse(u.shouldRecord(key: "name", time: 14))
        u.breakGroup()
        XCTAssertTrue(u.shouldRecord(key: "name", time: 14.1))
    }
}
