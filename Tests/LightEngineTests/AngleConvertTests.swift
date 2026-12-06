import XCTest
@testable import LightEngine

final class AngleConvertTests: XCTestCase {
    func testToRadians() {
        XCTAssertEqual(AngleConvert.radians(degrees: 180), Double.pi, accuracy: 1e-12)
        XCTAssertEqual(AngleConvert.radians(degrees: -90), -Double.pi / 2, accuracy: 1e-12)
        XCTAssertEqual(AngleConvert.radians(degrees: 0), 0, accuracy: 1e-12)
    }

    func testToDegrees() {
        XCTAssertEqual(AngleConvert.degrees(radians: Double.pi / 4), 45, accuracy: 1e-12)
        XCTAssertEqual(AngleConvert.degrees(radians: 2 * Double.pi), 360, accuracy: 1e-12)
        XCTAssertEqual(AngleConvert.degrees(radians: AngleConvert.radians(degrees: 33)), 33, accuracy: 1e-12)
    }
}
