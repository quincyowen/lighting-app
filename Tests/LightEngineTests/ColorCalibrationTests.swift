import XCTest
@testable import LightEngine

final class ColorCalibrationTests: XCTestCase {
    func testGains() {
        XCTAssertEqual(ColorCalibration.gains(measuredWhite: [1, 0.8, 0.5]), [0.5, 0.625, 1])
        XCTAssertEqual(ColorCalibration.gains(measuredWhite: [1, 0, 1]), [1, 1, 1])
        XCTAssertEqual(ColorCalibration.gains(measuredWhite: [1, 1]), [1, 1, 1])
    }

    func testApply() {
        XCTAssertEqual(ColorCalibration.apply([1, 1, 1], matrix: [[0.5, 0, 0], [0, 0.625, 0], [0, 0, 1]]), [0.5, 0.625, 1])
        XCTAssertEqual(ColorCalibration.apply([1, 0.5, 0], matrix: [[1, 0.2, 0], [0, 1, 0], [0, 0, 1]]), [1, 0.5, 0])
        XCTAssertEqual(ColorCalibration.apply([0.5, 0.5, 0.5], matrix: [[1, -0.2, 0], [0, 1, 0], [0.5, 0, 1]]), [0.4, 0.5, 0.75])
        XCTAssertEqual(ColorCalibration.apply([2, 0.5, -1], matrix: [[1]]), [1, 0.5, 0])
        XCTAssertEqual(ColorCalibration.apply([0.5], matrix: [[1, 0, 0], [0, 1, 0], [0, 0, 1]]), [0.5, 0, 0])
    }
}
