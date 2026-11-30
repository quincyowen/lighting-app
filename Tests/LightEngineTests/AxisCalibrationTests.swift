import XCTest
@testable import LightEngine

final class AxisCalibrationTests: XCTestCase {
    func testDegrees() {
        let pan = AxisCalibration(rangeDegrees: 540)
        XCTAssertEqual(pan.degrees(forValue: 0), -270, accuracy: 1e-9)
        XCTAssertEqual(pan.degrees(forValue: 1), 270, accuracy: 1e-9)
        XCTAssertEqual(pan.degrees(forValue: 0.5), 0, accuracy: 1e-9)
        XCTAssertEqual(AxisCalibration(rangeDegrees: 540, invert: true).degrees(forValue: 0.25), 135, accuracy: 1e-9)
        XCTAssertEqual(AxisCalibration(rangeDegrees: 270, offsetDegrees: 10).degrees(forValue: 0.5), 10, accuracy: 1e-9)
    }

    func testValue() {
        XCTAssertEqual(AxisCalibration(rangeDegrees: 540).value(forDegrees: 135), 0.75, accuracy: 1e-9)
        XCTAssertEqual(AxisCalibration(rangeDegrees: 540, invert: true).value(forDegrees: 135), 0.25, accuracy: 1e-9)
        XCTAssertEqual(AxisCalibration(rangeDegrees: 540, offsetDegrees: 10).value(forDegrees: 0), 0.5 - 10.0 / 540.0, accuracy: 1e-9)
        XCTAssertEqual(AxisCalibration(rangeDegrees: 540).value(forDegrees: 1000), 1, accuracy: 1e-9)
        XCTAssertEqual(AxisCalibration(rangeDegrees: 0).value(forDegrees: 30), 0.5, accuracy: 1e-9)
    }
}
