import XCTest
@testable import LightEngine

final class OrbitControllerTests: XCTestCase {
    func testIdleDragDoesNothingAndOrbitDrag() {
        var c = OrbitController(orbit: OrbitState(azimuth: 0, elevation: 20, radius: 10), target: [0, 0, 0])
        XCTAssertEqual(c.mode, .idle)
        c.drag(dx: 50, dy: 50)
        XCTAssertEqual(c.orbit, OrbitState(azimuth: 0, elevation: 20, radius: 10))
        c.begin(rightButton: false, shift: false)
        XCTAssertEqual(c.mode, .orbit)
        c.drag(dx: 20, dy: 10)
        XCTAssertEqual(c.orbit.azimuth, 350, accuracy: 1e-9)
        XCTAssertEqual(c.orbit.elevation, 25, accuracy: 1e-9)
        XCTAssertEqual(c.target, [0, 0, 0])
        c.end()
        XCTAssertEqual(c.mode, .idle)
    }

    func testPanScalesWithRadius() {
        var c = OrbitController(orbit: OrbitState(azimuth: 350, elevation: 25, radius: 10), target: [1, 2, 3])
        c.begin(rightButton: true, shift: false)
        XCTAssertEqual(c.mode, .pan)
        c.drag(dx: 10, dy: -4)
        let want = CameraPan.pan(target: [1, 2, 3], azimuthDegrees: 350, elevationDegrees: 25, dx: 10, dy: -4, unitsPerPoint: 0.1)
        for i in 0..<3 { XCTAssertEqual(c.target[i], want[i], accuracy: 1e-9) }
        XCTAssertEqual(c.orbit.azimuth, 350, accuracy: 1e-9)
        var s = OrbitController(orbit: OrbitState(azimuth: 0, elevation: 0, radius: 5), target: [0, 0, 0])
        s.begin(rightButton: false, shift: true)
        XCTAssertEqual(s.mode, .pan)
    }

    func testScrollZoomClamps() {
        var c = OrbitController(orbit: OrbitState(azimuth: 0, elevation: 0, radius: 10), target: [0, 0, 0])
        c.scroll(steps: 1)
        XCTAssertEqual(c.orbit.radius, 9, accuracy: 1e-9)
        c.scroll(steps: -100)
        XCTAssertEqual(c.orbit.radius, 100, accuracy: 1e-9)
        c.minRadius = 2
        c.scroll(steps: 500)
        XCTAssertEqual(c.orbit.radius, 2, accuracy: 1e-9)
        XCTAssertEqual(c.mode, .idle)
    }
}
