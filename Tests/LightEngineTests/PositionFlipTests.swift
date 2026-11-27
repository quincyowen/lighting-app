import XCTest
@testable import LightEngine

final class PositionFlipTests: XCTestCase {
    func testFlip() {
        XCTAssertEqual(PositionFlip.flip(pan: 90, tilt: 30, panRange: 540), [-90, -30])
        XCTAssertEqual(PositionFlip.flip(pan: -200, tilt: -10, panRange: 540), [-20, 10])
        XCTAssertEqual(PositionFlip.flip(pan: 250, tilt: 0, panRange: 540), [70, 0])
        XCTAssertNil(PositionFlip.flip(pan: 50, tilt: 0, panRange: 200))
    }

    func testConversions() {
        XCTAssertEqual(PositionFlip.degrees(normalized: 0.75, range: 540), 135)
        XCTAssertEqual(PositionFlip.degrees(normalized: 0.5, range: 270), 0)
        XCTAssertEqual(PositionFlip.normalized(degrees: -135, range: 540), 0.25)
    }
}
