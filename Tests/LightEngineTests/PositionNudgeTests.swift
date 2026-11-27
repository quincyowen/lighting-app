import XCTest
@testable import LightEngine

final class PositionNudgeTests: XCTestCase {
    func testApply() {
        XCTAssertEqual(PositionNudge.apply(0.5, steps: 3, fine: false), 0.53, accuracy: 1e-9)
        XCTAssertEqual(PositionNudge.apply(0.5, steps: -2, fine: true), 0.498, accuracy: 1e-9)
        XCTAssertEqual(PositionNudge.apply(0.995, steps: 1, fine: false), 1)
        XCTAssertEqual(PositionNudge.apply(0.0, steps: -1, fine: true), 0)
    }

    func testDirection() {
        XCTAssertEqual(PositionNudge.direction(key: "left"), [-1, 0])
        XCTAssertEqual(PositionNudge.direction(key: "right"), [1, 0])
        XCTAssertEqual(PositionNudge.direction(key: "up"), [0, 1])
        XCTAssertEqual(PositionNudge.direction(key: "down"), [0, -1])
        XCTAssertEqual(PositionNudge.direction(key: "Left"), [0, 0])
    }
}
