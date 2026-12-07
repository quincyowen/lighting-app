import XCTest
@testable import LightEngine

final class PickRadiusTests: XCTestCase {
    func testConversions() {
        XCTAssertEqual(PickRadius.worldRadius(pixels: 8, depth: 10, fovYDegrees: 90, viewHeight: 200), 0.8, accuracy: 1e-9)
        XCTAssertEqual(PickRadius.pixelRadius(world: 1, depth: 10, fovYDegrees: 90, viewHeight: 200), 10, accuracy: 1e-9)
        XCTAssertEqual(PickRadius.worldRadius(pixels: 8, depth: 20, fovYDegrees: 90, viewHeight: 200), 1.6, accuracy: 1e-9)
        let w = PickRadius.worldRadius(pixels: 12, depth: 7, fovYDegrees: 45, viewHeight: 600)
        XCTAssertEqual(PickRadius.pixelRadius(world: w, depth: 7, fovYDegrees: 45, viewHeight: 600), 12, accuracy: 1e-9)
    }

    func testInvalidIsZero() {
        XCTAssertEqual(PickRadius.worldRadius(pixels: 8, depth: 0, fovYDegrees: 90, viewHeight: 200), 0)
        XCTAssertEqual(PickRadius.worldRadius(pixels: 8, depth: 10, fovYDegrees: 180, viewHeight: 200), 0)
        XCTAssertEqual(PickRadius.pixelRadius(world: 1, depth: 10, fovYDegrees: 90, viewHeight: 0), 0)
        XCTAssertEqual(PickRadius.pixelRadius(world: .nan, depth: 10, fovYDegrees: 90, viewHeight: 200), 0)
        XCTAssertEqual(PickRadius.worldRadius(pixels: 8, depth: .infinity, fovYDegrees: 90, viewHeight: 200), 0)
    }
}
