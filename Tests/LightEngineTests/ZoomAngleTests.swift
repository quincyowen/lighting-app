import XCTest
@testable import LightEngine

final class ZoomAngleTests: XCTestCase {
    func testAngle() {
        XCTAssertEqual(ZoomAngle.angle(value: 0, minAngle: 4, maxAngle: 44), 4, accuracy: 1e-12)
        XCTAssertEqual(ZoomAngle.angle(value: 0.5, minAngle: 4, maxAngle: 44), 24, accuracy: 1e-12)
        XCTAssertEqual(ZoomAngle.angle(value: 0.25, minAngle: 4, maxAngle: 44, narrowAtZero: false), 34, accuracy: 1e-12)
        XCTAssertEqual(ZoomAngle.angle(value: 3, minAngle: 4, maxAngle: 44), 44, accuracy: 1e-12)
    }

    func testValue() {
        XCTAssertEqual(ZoomAngle.value(angle: 24, minAngle: 4, maxAngle: 44), 0.5, accuracy: 1e-12)
        XCTAssertEqual(ZoomAngle.value(angle: 34, minAngle: 4, maxAngle: 44, narrowAtZero: false), 0.25, accuracy: 1e-12)
        XCTAssertEqual(ZoomAngle.value(angle: 90, minAngle: 4, maxAngle: 44), 1, accuracy: 1e-12)
        XCTAssertEqual(ZoomAngle.value(angle: 10, minAngle: 20, maxAngle: 20), 0, accuracy: 1e-12)
    }
}
