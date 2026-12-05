import XCTest
@testable import LightEngine

final class GoboSpinMapTests: XCTestCase {
    func testDmxFromSpeed() {
        XCTAssertEqual(GoboSpinMap.dmx(speed: 0.1, stop: 0, cwSlow: 64, cwFast: 127, ccwSlow: 128, ccwFast: 191), 70)
        XCTAssertEqual(GoboSpinMap.dmx(speed: -1, stop: 0, cwSlow: 64, cwFast: 127, ccwSlow: 128, ccwFast: 191), 191)
        XCTAssertEqual(GoboSpinMap.dmx(speed: 0, stop: 0, cwSlow: 64, cwFast: 127, ccwSlow: 128, ccwFast: 191), 0)
        XCTAssertEqual(GoboSpinMap.dmx(speed: 5, stop: 0, cwSlow: 64, cwFast: 127, ccwSlow: 128, ccwFast: 191), 127)
        XCTAssertEqual(GoboSpinMap.dmx(speed: 0.5, stop: 255, cwSlow: 190, cwFast: 128, ccwSlow: 193, ccwFast: 255), 159)
        XCTAssertEqual(GoboSpinMap.dmx(speed: 0.0005, stop: 255, cwSlow: 190, cwFast: 128, ccwSlow: 193, ccwFast: 255), 255)
    }

    func testSpeedFromDmx() {
        XCTAssertEqual(GoboSpinMap.speed(dmx: 159, cwSlow: 190, cwFast: 128, ccwSlow: 193, ccwFast: 255), 0.5, accuracy: 1e-9)
        XCTAssertEqual(GoboSpinMap.speed(dmx: 160, cwSlow: 64, cwFast: 127, ccwSlow: 128, ccwFast: 191), -32.0 / 63, accuracy: 1e-9)
        XCTAssertEqual(GoboSpinMap.speed(dmx: 10, cwSlow: 64, cwFast: 127, ccwSlow: 128, ccwFast: 191), 0)
        XCTAssertEqual(GoboSpinMap.speed(dmx: 64, cwSlow: 64, cwFast: 64, ccwSlow: 128, ccwFast: 191), 1)
    }
}
