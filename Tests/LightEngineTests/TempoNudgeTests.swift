import XCTest
@testable import LightEngine

final class TempoNudgeTests: XCTestCase {
    func testNudge() {
        XCTAssertEqual(TempoNudge.nudged(120, percent: 5), 126, accuracy: 1e-9)
        XCTAssertEqual(TempoNudge.nudged(120, percent: -10), 108, accuracy: 1e-9)
        XCTAssertEqual(TempoNudge.nudged(290, percent: 10), 300)
        XCTAssertEqual(TempoNudge.nudged(21, percent: -50), 20)
    }

    func testHalveDouble() {
        XCTAssertEqual(TempoNudge.halved(120), 60)
        XCTAssertEqual(TempoNudge.halved(30), 30)
        XCTAssertEqual(TempoNudge.doubled(128), 256)
        XCTAssertEqual(TempoNudge.doubled(200), 200)
        XCTAssertEqual(TempoNudge.doubled(10), 20)
    }
}
