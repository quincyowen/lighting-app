import XCTest
@testable import LightEngine

final class HoldProgressTests: XCTestCase {
    func testProgress() {
        XCTAssertEqual(HoldProgress.progress(pressedAt: nil, now: 5, hold: 1), 0)
        XCTAssertEqual(HoldProgress.progress(pressedAt: 10, now: 10.25, hold: 1), 0.25, accuracy: 1e-9)
        XCTAssertEqual(HoldProgress.progress(pressedAt: 10, now: 9, hold: 1), 0)
        XCTAssertEqual(HoldProgress.progress(pressedAt: 10, now: 30, hold: 1), 1)
        XCTAssertEqual(HoldProgress.progress(pressedAt: 10, now: 10, hold: 0), 1)
    }

    func testFired() {
        XCTAssertFalse(HoldProgress.fired(pressedAt: 10, now: 10.9, hold: 1))
        XCTAssertTrue(HoldProgress.fired(pressedAt: 10, now: 11, hold: 1))
        XCTAssertFalse(HoldProgress.fired(pressedAt: nil, now: 11, hold: 0))
    }
}
