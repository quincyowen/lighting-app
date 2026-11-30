import XCTest
@testable import LightEngine

final class BeamCalibrationTests: XCTestCase {
    func testOffsets() {
        XCTAssertEqual(BeamCalibration.offsets(fixture: [0, 0, 5], target: [5, 0], measured: [5, 1]), [-11.31, -0.562])
        XCTAssertEqual(BeamCalibration.offsets(fixture: [0, 0, 5], target: [5, 0], measured: [5, 0]), [0, 0])
        XCTAssertEqual(BeamCalibration.offsets(fixture: [2, 2, 4], target: [2, 6], measured: [2, 5]), [0, 8.13])
    }

    func testPanWrap() {
        XCTAssertEqual(BeamCalibration.offsets(fixture: [0, 0, 5], target: [-5, -0.1], measured: [-5, 0.1]), [2.292, 0.0])
    }

    func testBadInput() {
        XCTAssertNil(BeamCalibration.offsets(fixture: [0, 0, 0], target: [1, 0], measured: [1, 1]))
        XCTAssertNil(BeamCalibration.offsets(fixture: [0, 0], target: [1, 0], measured: [1, 1]))
        XCTAssertNil(BeamCalibration.offsets(fixture: [0, 0, 5], target: [1], measured: [1, 1]))
    }
}
