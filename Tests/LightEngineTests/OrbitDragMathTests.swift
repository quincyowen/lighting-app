import XCTest
@testable import LightEngine

final class OrbitDragMathTests: XCTestCase {
    func testDrag() {
        XCTAssertEqual(OrbitDragMath.drag(OrbitState(azimuth: 10, elevation: 20, radius: 5), dx: 20, dy: 0, degreesPerPoint: 1), OrbitState(azimuth: 350, elevation: 20, radius: 5))
        XCTAssertEqual(OrbitDragMath.drag(OrbitState(azimuth: 350, elevation: 20, radius: 5), dx: -20, dy: 100, degreesPerPoint: 0.5), OrbitState(azimuth: 0, elevation: 70, radius: 5))
        XCTAssertEqual(OrbitDragMath.drag(OrbitState(azimuth: 0, elevation: 80, radius: 5), dx: 0, dy: 50, degreesPerPoint: 1).elevation, 89)
        XCTAssertEqual(OrbitDragMath.drag(OrbitState(azimuth: 0, elevation: -80, radius: 5), dx: 720, dy: -50, degreesPerPoint: 1), OrbitState(azimuth: 0, elevation: -89, radius: 5))
    }

    func testZoom() {
        XCTAssertEqual(OrbitDragMath.zoom(OrbitState(azimuth: 0, elevation: 0, radius: 10), steps: 1, factorPerStep: 0.5, minRadius: 1, maxRadius: 50).radius, 5, accuracy: 1e-9)
        XCTAssertEqual(OrbitDragMath.zoom(OrbitState(azimuth: 0, elevation: 0, radius: 10), steps: -3, factorPerStep: 0.5, minRadius: 1, maxRadius: 50).radius, 50)
        XCTAssertEqual(OrbitDragMath.zoom(OrbitState(azimuth: 30, elevation: 10, radius: 2), steps: 2, factorPerStep: 0.5, minRadius: 1, maxRadius: 50), OrbitState(azimuth: 30, elevation: 10, radius: 1))
    }
}
