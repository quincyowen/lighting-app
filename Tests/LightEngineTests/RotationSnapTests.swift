import XCTest
@testable import LightEngine

final class RotationSnapTests: XCTestCase {
    func testNormalizedAndSnapped() {
        XCTAssertEqual(RotationSnap.normalized(190), -170, accuracy: 1e-9)
        XCTAssertEqual(RotationSnap.normalized(-190), 170, accuracy: 1e-9)
        XCTAssertEqual(RotationSnap.normalized(180), -180, accuracy: 1e-9)
        XCTAssertEqual(RotationSnap.normalized(540), -180, accuracy: 1e-9)
        XCTAssertEqual(RotationSnap.snapped(22), 15, accuracy: 1e-9)
        XCTAssertEqual(RotationSnap.snapped(23), 30, accuracy: 1e-9)
        XCTAssertEqual(RotationSnap.snapped(-7.5), -15, accuracy: 1e-9)
        XCTAssertEqual(RotationSnap.snapped(181), -180, accuracy: 1e-9)
        XCTAssertEqual(RotationSnap.snapped(37.2, step: 0), 37.2, accuracy: 1e-9)
    }

    func testAngle() {
        XCTAssertEqual(RotationSnap.angle(centerX: 0, centerY: 0, x: 0, y: -5), 0, accuracy: 1e-9)
        XCTAssertEqual(RotationSnap.angle(centerX: 0, centerY: 0, x: 5, y: 0), 90, accuracy: 1e-9)
        XCTAssertEqual(RotationSnap.angle(centerX: 0, centerY: 0, x: 0, y: 5), -180, accuracy: 1e-9)
        XCTAssertEqual(RotationSnap.angle(centerX: 10, centerY: 10, x: 5, y: 10), -90, accuracy: 1e-9)
    }
}
