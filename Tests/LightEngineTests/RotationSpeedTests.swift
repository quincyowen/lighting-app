import XCTest
@testable import LightEngine

final class RotationSpeedTests: XCTestCase {
    let r = RotationSpeed.Ranges(stop: 0...9, cw: 10...127, ccw: 128...255, cwFastAtHigh: false, ccwFastAtHigh: true)

    func testValue() {
        XCTAssertEqual(RotationSpeed.value(speed: 0, ranges: r), 0)
        XCTAssertEqual(RotationSpeed.value(speed: 1, ranges: r), 10)
        XCTAssertEqual(RotationSpeed.value(speed: 0.5, ranges: r), 68)
        XCTAssertEqual(RotationSpeed.value(speed: -1, ranges: r), 255)
        XCTAssertEqual(RotationSpeed.value(speed: -0.5, ranges: r), 192)
        XCTAssertEqual(RotationSpeed.value(speed: -7, ranges: r), 255)
    }

    func testSpeed() {
        XCTAssertEqual(RotationSpeed.speed(forValue: 5, ranges: r), 0)
        XCTAssertEqual(RotationSpeed.speed(forValue: 10, ranges: r), 1)
        XCTAssertEqual(RotationSpeed.speed(forValue: 127, ranges: r), 0)
        XCTAssertEqual(RotationSpeed.speed(forValue: 255, ranges: r), -1)
        XCTAssertEqual(RotationSpeed.speed(forValue: 128, ranges: r), 0)
        XCTAssertNil(RotationSpeed.speed(forValue: 300, ranges: r))
    }
}
