import XCTest
@testable import LightEngine

final class ScreenRayTests: XCTestCase {
    func near(_ a: [Double]?, _ b: [Double], file: StaticString = #filePath, line: UInt = #line) {
        guard let a = a, a.count == b.count else { return XCTFail("got \(String(describing: a))", file: file, line: line) }
        for i in 0..<b.count { XCTAssertEqual(a[i], b[i], accuracy: 1e-6, file: file, line: line) }
    }

    func testCenterAndEdge() {
        near(ScreenRay.direction(x: 50, y: 50, eye: [0, 0, 5], target: [0, 0, 0], fovYDegrees: 90, width: 100, height: 100), [0, 0, -1])
        near(ScreenRay.direction(x: 0, y: 50, eye: [0, 0, 5], target: [0, 0, 0], fovYDegrees: 90, width: 100, height: 100), [-0.70710678, 0, -0.70710678])
        near(ScreenRay.direction(x: 50, y: 0, eye: [0, 0, 5], target: [0, 0, 0], fovYDegrees: 90, width: 100, height: 100), [0, 0.70710678, -0.70710678])
    }

    func testRoundTripThroughProjection() {
        let eye = [0.0, 5, 10], target = [0.0, 0, 0], point = [1.0, 2, -3]
        guard let s = PinholeProject.project(point: point, eye: eye, target: target, fovYDegrees: 50, width: 800, height: 450) else { return XCTFail("projection") }
        guard let dir = ScreenRay.direction(x: s.x, y: s.y, eye: eye, target: target, fovYDegrees: 50, width: 800, height: 450) else { return XCTFail("ray") }
        let miss = RayPick.distance(point: point, origin: eye, direction: dir) ?? 99
        XCTAssertEqual(miss, 0, accuracy: 1e-6)
    }

    func testRejects() {
        XCTAssertNil(ScreenRay.direction(x: 0, y: 0, eye: [0, 5, 0], target: [0, 0, 0], fovYDegrees: 60, width: 100, height: 100))
        XCTAssertNil(ScreenRay.direction(x: 0, y: 0, eye: [0, 0, 5], target: [0, 0, 0], fovYDegrees: 180, width: 100, height: 100))
        XCTAssertNil(ScreenRay.direction(x: 0, y: 0, eye: [0, 0], target: [0, 0, 0], fovYDegrees: 60, width: 100, height: 100))
        XCTAssertNil(ScreenRay.direction(x: 0, y: 0, eye: [1, 1, 1], target: [1, 1, 1], fovYDegrees: 60, width: 100, height: 100))
        XCTAssertNil(ScreenRay.direction(x: 0, y: 0, eye: [0, 0, 5], target: [0, 0, 0], fovYDegrees: 60, width: 0, height: 100))
    }
}
