import XCTest
@testable import LightEngine

final class FocusAimTests: XCTestCase {
    func testAngles() {
        let a = FocusAim.angles(fixture: [0, 0, 6000], target: [0, 6000, 0])
        XCTAssertEqual(a?.pan ?? 99, 0, accuracy: 1e-9)
        XCTAssertEqual(a?.tilt ?? 0, 45, accuracy: 1e-9)
        let b = FocusAim.angles(fixture: [0, 0, 5], target: [3, 0, 1])
        XCTAssertEqual(b?.pan ?? 0, 90, accuracy: 1e-9)
        XCTAssertEqual(b?.tilt ?? 0, 36.8699, accuracy: 1e-4)
        let c = FocusAim.angles(fixture: [0, 0, 5], target: [0, 0, 0])
        XCTAssertEqual(c?.pan, 0)
        XCTAssertEqual(c?.tilt, 0)
        let d = FocusAim.angles(fixture: [0, 0, 0], target: [-2, -2, 0], hanging: false)
        XCTAssertEqual(d?.pan ?? 0, -135, accuracy: 1e-9)
        XCTAssertEqual(d?.tilt ?? 0, 90, accuracy: 1e-9)
        XCTAssertNil(FocusAim.angles(fixture: [1, 1, 1], target: [1, 1, 1]))
        XCTAssertNil(FocusAim.angles(fixture: [1, 1], target: [1, 1, 1]))
    }

    func testDMX() {
        let m = FocusAim.dmx(pan: 90, tilt: 45)
        XCTAssertEqual(m.pan, 0.5 + 90.0 / 540, accuracy: 1e-12)
        XCTAssertEqual(m.tilt, 0.5 + 45.0 / 270, accuracy: 1e-12)
        XCTAssertEqual(FocusAim.dmx(pan: -400, tilt: 200).pan, 0)
        XCTAssertEqual(FocusAim.dmx(pan: -400, tilt: 200).tilt, 1)
        XCTAssertEqual(FocusAim.dmx(pan: 10, tilt: 10, panRange: 0, tiltRange: -1).pan, 0.5)
    }
}
