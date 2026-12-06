import XCTest
@testable import LightEngine

final class AngleWrapTests: XCTestCase {
func testWrap() {
        XCTAssertEqual(AngleWrap.wrap180(190), -170)
        XCTAssertEqual(AngleWrap.wrap180(-180), 180)
        XCTAssertEqual(AngleWrap.wrap180(180), 180)
        XCTAssertEqual(AngleWrap.wrap180(725), 5)
        XCTAssertEqual(AngleWrap.wrap360(-90), 270)
        XCTAssertEqual(AngleWrap.wrap360(360), 0)
        XCTAssertEqual(AngleWrap.wrap360(450), 90)
    }

    func testDelta() {
        XCTAssertEqual(AngleWrap.delta(from: 350, to: 10), 20)
        XCTAssertEqual(AngleWrap.delta(from: 10, to: 350), -20)
        XCTAssertEqual(AngleWrap.delta(from: 0, to: 180), 180)
    }
}
