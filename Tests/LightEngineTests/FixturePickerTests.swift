import XCTest
@testable import LightEngine

final class FixturePickerTests: XCTestCase {
    let eye = [0.0, 0, 10], target = [0.0, 0, 0]

    func testNearestAlongCenterRay() {
        let ps: [[Double]] = [[0, 0, 0], [0, 0, 5], [3, 0, 0]]
        XCTAssertEqual(FixturePicker.pick(x: 50, y: 50, eye: eye, target: target, fovYDegrees: 60, width: 100, height: 100, positions: ps, radius: 0.5), 1)
        XCTAssertEqual(FixturePicker.pick(x: 50, y: 50, eye: eye, target: target, fovYDegrees: 60, width: 100, height: 100, positions: [[0, 0, 0], [0, 0, 0]], radius: 0.5), 0)
    }

    func testPicksOffCenterFixtureAtItsProjectedPixel() {
        let ps: [[Double]] = [[0, 0, 0], [3, 1, -2], [1], [-4, 0, 0]]
        guard let s = PinholeProject.project(point: ps[1], eye: eye, target: target, fovYDegrees: 60, width: 800, height: 600) else { return XCTFail("projection") }
        XCTAssertEqual(FixturePicker.pick(x: s.x, y: s.y, eye: eye, target: target, fovYDegrees: 60, width: 800, height: 600, positions: ps, radius: 0.3), 1)
    }

    func testMissesAndBadCamera() {
        let ps: [[Double]] = [[0, 0, 0]]
        XCTAssertNil(FixturePicker.pick(x: 0, y: 0, eye: eye, target: target, fovYDegrees: 60, width: 100, height: 100, positions: ps, radius: 0.5))
        XCTAssertNil(FixturePicker.pick(x: 50, y: 50, eye: [0, 10, 0], target: target, fovYDegrees: 60, width: 100, height: 100, positions: ps, radius: 0.5))
        XCTAssertNil(FixturePicker.pick(x: 50, y: 50, eye: eye, target: target, fovYDegrees: 60, width: 100, height: 100, positions: [], radius: 0.5))
    }
}
