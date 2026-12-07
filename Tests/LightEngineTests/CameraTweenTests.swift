import XCTest
@testable import LightEngine

final class CameraTweenTests: XCTestCase {
    let a = OrbitState(azimuth: 350, elevation: 10, radius: 4)
    let b = OrbitState(azimuth: 10, elevation: 30, radius: 8)

    func same(_ s: OrbitState, _ az: Double, _ el: Double, _ r: Double, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(s.azimuth, az, accuracy: 1e-9, file: file, line: line)
        XCTAssertEqual(s.elevation, el, accuracy: 1e-9, file: file, line: line)
        XCTAssertEqual(s.radius, r, accuracy: 1e-9, file: file, line: line)
    }

    func testShortWayAndEasing() {
        same(CameraTween.step(from: a, to: b, t: 0.5), 0, 20, 6)
        same(CameraTween.step(from: a, to: b, t: 1), 10, 30, 8)
        XCTAssertEqual(CameraTween.step(from: a, to: b, t: 0.25).radius, 4.625, accuracy: 1e-9)
        same(CameraTween.step(from: b, to: a, t: 0.5), 0, 20, 6)
        same(CameraTween.step(from: OrbitState(azimuth: 0, elevation: 0, radius: 1), to: OrbitState(azimuth: 90, elevation: 0, radius: 1), t: 0.5), 45, 0, 1)
    }

    func testClamping() {
        same(CameraTween.step(from: a, to: b, t: 2), 10, 30, 8)
        same(CameraTween.step(from: a, to: b, t: -1), 350, 10, 4)
        same(CameraTween.step(from: a, to: b, t: .nan), 350, 10, 4)
    }
}
