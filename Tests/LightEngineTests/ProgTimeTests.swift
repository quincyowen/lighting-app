import XCTest
@testable import LightEngine

final class ProgTimeTests: XCTestCase {
    func testFade() {
        XCTAssertEqual(ProgTime.value(from: 0, to: 100, elapsed: 0.5, time: 2, snap: false, snapPercent: 0), 25)
        XCTAssertEqual(ProgTime.value(from: 80, to: 20, elapsed: 1, time: 2, snap: false, snapPercent: 0), 50)
        XCTAssertEqual(ProgTime.value(from: 0, to: 100, elapsed: 3, time: 2, snap: false, snapPercent: 0), 100)
        XCTAssertEqual(ProgTime.value(from: 0, to: 100, elapsed: -1, time: 2, snap: false, snapPercent: 0), 0)
        XCTAssertEqual(ProgTime.value(from: 0, to: 100, elapsed: 0, time: 0, snap: false, snapPercent: 0), 100)
    }

    func testSnap() {
        XCTAssertEqual(ProgTime.value(from: 1, to: 4, elapsed: 0.9, time: 2, snap: true, snapPercent: 0.5), 1)
        XCTAssertEqual(ProgTime.value(from: 1, to: 4, elapsed: 1, time: 2, snap: true, snapPercent: 0.5), 4)
        XCTAssertEqual(ProgTime.value(from: 1, to: 4, elapsed: 0.01, time: 2, snap: true, snapPercent: -3), 4)
        XCTAssertEqual(ProgTime.value(from: 1, to: 4, elapsed: 1.99, time: 2, snap: true, snapPercent: 7), 1)
        XCTAssertEqual(ProgTime.value(from: 1, to: 4, elapsed: 0, time: 2, snap: true, snapPercent: 0), 1)
        XCTAssertTrue(ProgTime.done(elapsed: 2, time: 2))
        XCTAssertFalse(ProgTime.done(elapsed: 1.9, time: 2))
        XCTAssertTrue(ProgTime.done(elapsed: 0, time: 0))
    }
}
