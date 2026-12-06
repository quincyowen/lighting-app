import XCTest
@testable import LightEngine

final class PinholeProjectTests: XCTestCase {
    private func close(_ p: ScreenPos?, _ x: Double, _ y: Double, _ z: Double, file: StaticString = #filePath, line: UInt = #line) {
        guard let p else { return XCTFail("nil", file: file, line: line) }
        XCTAssertEqual(p.x, x, accuracy: 1e-9, file: file, line: line)
        XCTAssertEqual(p.y, y, accuracy: 1e-9, file: file, line: line)
        XCTAssertEqual(p.depth, z, accuracy: 1e-9, file: file, line: line)
    }

    func testProject() {
        let e = [0.0, 0, 10], t = [0.0, 0, 0]
        close(PinholeProject.project(point: [0, 0, 0], eye: e, target: t, fovYDegrees: 90, width: 200, height: 100), 100, 50, 10)
        close(PinholeProject.project(point: [1, 0, 0], eye: e, target: t, fovYDegrees: 90, width: 200, height: 100), 105, 50, 10)
        close(PinholeProject.project(point: [0, 2, 0], eye: e, target: t, fovYDegrees: 90, width: 200, height: 100), 100, 40, 10)
        close(PinholeProject.project(point: [0, 0, 5], eye: e, target: t, fovYDegrees: 90, width: 200, height: 100), 100, 50, 5)
    }

    func testRejects() {
        XCTAssertNil(PinholeProject.project(point: [0, 0, 20], eye: [0, 0, 10], target: [0, 0, 0], fovYDegrees: 90, width: 200, height: 100))
        XCTAssertNil(PinholeProject.project(point: [0, 0, 0], eye: [1, 1, 1], target: [1, 1, 1], fovYDegrees: 90, width: 200, height: 100))
        XCTAssertNil(PinholeProject.project(point: [0, 0, 0], eye: [0, 10, 0], target: [0, 0, 0], fovYDegrees: 90, width: 200, height: 100))
        XCTAssertNil(PinholeProject.project(point: [0, 0], eye: [0, 0, 10], target: [0, 0, 0], fovYDegrees: 90, width: 200, height: 100))
        XCTAssertNil(PinholeProject.project(point: [0, 0, 0], eye: [0, 0, 10], target: [0, 0, 0], fovYDegrees: 180, width: 200, height: 100))
    }
}
