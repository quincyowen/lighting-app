import XCTest
@testable import LightEngine

final class ThrowGeometryTests: XCTestCase {
    func testDistanceAndTilt() {
        XCTAssertEqual(ThrowGeometry.distance(height: 3, horizontal: 4), 5, accuracy: 1e-9)
        XCTAssertEqual(ThrowGeometry.tiltDegrees(height: 5, horizontal: 5), 45, accuracy: 1e-9)
        XCTAssertEqual(ThrowGeometry.tiltDegrees(height: 6, horizontal: 0), 0, accuracy: 1e-9)
        XCTAssertEqual(ThrowGeometry.tiltDegrees(height: 0, horizontal: 3), 90, accuracy: 1e-9)
        XCTAssertEqual(ThrowGeometry.tiltDegrees(height: 2, horizontal: -2), 45, accuracy: 1e-9)
        XCTAssertEqual(ThrowGeometry.tiltDegrees(height: 0, horizontal: 0), 0)
    }

    func testSpot() {
        XCTAssertEqual(ThrowGeometry.spotDiameter(distance: 10, beamAngleDegrees: 90), 20, accuracy: 1e-9)
        XCTAssertEqual(ThrowGeometry.spotDiameter(distance: 8, beamAngleDegrees: 30), 16 * tan(15 * Double.pi / 180), accuracy: 1e-9)
        XCTAssertEqual(ThrowGeometry.spotDiameter(distance: 10, beamAngleDegrees: 0), 0)
        XCTAssertEqual(ThrowGeometry.spotDiameter(distance: -1, beamAngleDegrees: 20), 0)
    }
}
