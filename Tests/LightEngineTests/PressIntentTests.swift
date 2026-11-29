import XCTest
@testable import LightEngine

final class PressIntentTests: XCTestCase {
    func testKind() {
        XCTAssertEqual(PressIntent.kind(pressedAt: 10, releasedAt: 10.1), .tap)
        XCTAssertEqual(PressIntent.kind(pressedAt: 10, releasedAt: 10.5), .hold)
        XCTAssertEqual(PressIntent.kind(pressedAt: 10, releasedAt: 10.5, holdThreshold: 1), .tap)
        XCTAssertEqual(PressIntent.kind(pressedAt: 10, releasedAt: 9), .tap)
        XCTAssertEqual(PressIntent.kind(pressedAt: 0, releasedAt: 0.3), .hold)
    }

    func testState() {
        XCTAssertTrue(PressIntent.stateAfter(press: .tap, wasOn: false))
        XCTAssertFalse(PressIntent.stateAfter(press: .tap, wasOn: true))
        XCTAssertFalse(PressIntent.stateAfter(press: .hold, wasOn: false))
        XCTAssertTrue(PressIntent.stateAfter(press: .hold, wasOn: true))
    }
}
