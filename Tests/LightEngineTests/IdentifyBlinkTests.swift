import XCTest
@testable import LightEngine

final class IdentifyBlinkTests: XCTestCase {
    func testLevel() {
        XCTAssertEqual(IdentifyBlink.level(time: 0), 1)
        XCTAssertEqual(IdentifyBlink.level(time: 0.2), 1)
        XCTAssertEqual(IdentifyBlink.level(time: 0.3), 0)
        XCTAssertEqual(IdentifyBlink.level(time: 0.55), 1)
        XCTAssertEqual(IdentifyBlink.level(time: 0.3, period: 1, duty: 0.25), 0)
        XCTAssertEqual(IdentifyBlink.level(time: 0.2, period: 1, duty: 0.25), 1)
        XCTAssertEqual(IdentifyBlink.level(time: 0.9, period: 1, duty: 0), 0)
        XCTAssertEqual(IdentifyBlink.level(time: 3, period: 0), 1)
    }

    func testFinished() {
        XCTAssertFalse(IdentifyBlink.finished(elapsed: 4.9, duration: 5))
        XCTAssertTrue(IdentifyBlink.finished(elapsed: 5, duration: 5))
        XCTAssertFalse(IdentifyBlink.finished(elapsed: 999, duration: 0))
    }
}
