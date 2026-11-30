import XCTest
@testable import LightEngine

final class PanTiltFlipTests: XCTestCase {
    func testEquivalents() {
        XCTAssertEqual(PanTiltFlip.equivalents(pan: 0, tilt: 30, panRange: 540, tiltRange: 270), [[-180, -30], [0, 30], [180, -30]])
        XCTAssertEqual(PanTiltFlip.equivalents(pan: 100, tilt: 0, panRange: 540, tiltRange: 270), [[-260, 0], [-80, 0], [100, 0]])
        XCTAssertEqual(PanTiltFlip.equivalents(pan: 0, tilt: 140, panRange: 540, tiltRange: 270), [])
        XCTAssertEqual(PanTiltFlip.equivalents(pan: 10, tilt: 20, panRange: 360, tiltRange: 180), [[-170, -20], [10, 20]])
    }

    func testFlip() {
        XCTAssertEqual(PanTiltFlip.flip(pan: 0, tilt: 30, panRange: 540, tiltRange: 270), [180, -30])
        XCTAssertEqual(PanTiltFlip.flip(pan: 180, tilt: -30, panRange: 540, tiltRange: 270), [-180, -30])
        XCTAssertEqual(PanTiltFlip.flip(pan: 400, tilt: 30, panRange: 540, tiltRange: 270), [-140, -30])
        XCTAssertNil(PanTiltFlip.flip(pan: 0, tilt: 30, panRange: 100, tiltRange: 270))
    }
}
