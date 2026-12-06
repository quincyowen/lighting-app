import XCTest
@testable import LightEngine

final class CameraFitTests: XCTestCase {
    func testDistance() {
        XCTAssertEqual(CameraFit.distance(width: 10, fovDegrees: 90, margin: 0), 5, accuracy: 1e-9)
        XCTAssertEqual(CameraFit.distance(width: 10, fovDegrees: 90, margin: 0.2), 6, accuracy: 1e-9)
        XCTAssertEqual(CameraFit.distance(width: 10, fovDegrees: 90, margin: -1), 5, accuracy: 1e-9)
        XCTAssertEqual(CameraFit.distance(width: 0, fovDegrees: 60, margin: 0), 0)
        XCTAssertEqual(CameraFit.distance(width: 4, fovDegrees: 60, margin: 0), 2 / tan(Double.pi / 6), accuracy: 1e-9)
    }

    func testVisibleWidth() {
        XCTAssertEqual(CameraFit.visibleWidth(distance: 5, fovDegrees: 90), 10, accuracy: 1e-9)
        XCTAssertEqual(CameraFit.visibleWidth(distance: 3, fovDegrees: 180), 0)
        XCTAssertEqual(CameraFit.visibleWidth(distance: -1, fovDegrees: 60), 0)
    }
}
