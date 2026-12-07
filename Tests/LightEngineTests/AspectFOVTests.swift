import XCTest
@testable import LightEngine

final class AspectFOVTests: XCTestCase {
    func testValues() {
        XCTAssertEqual(AspectFOV.horizontal(fovYDegrees: 90, aspect: 1) ?? -1, 90, accuracy: 1e-9)
        XCTAssertEqual(AspectFOV.horizontal(fovYDegrees: 90, aspect: 2) ?? -1, 126.86989764584402, accuracy: 1e-9)
        XCTAssertEqual(AspectFOV.horizontal(fovYDegrees: 60, aspect: 0.5) ?? -1, 32.204227503972655, accuracy: 1e-9)
    }

    func testRejects() {
        XCTAssertNil(AspectFOV.horizontal(fovYDegrees: 0, aspect: 1))
        XCTAssertNil(AspectFOV.horizontal(fovYDegrees: 180, aspect: 1))
        XCTAssertNil(AspectFOV.horizontal(fovYDegrees: 60, aspect: 0))
    }
}
