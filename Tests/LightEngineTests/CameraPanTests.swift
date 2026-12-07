import XCTest
@testable import LightEngine

final class CameraPanTests: XCTestCase {
    func near(_ a: [Double], _ b: [Double], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(a.count, b.count, file: file, line: line)
        for i in 0..<min(a.count, b.count) { XCTAssertEqual(a[i], b[i], accuracy: 1e-9, file: file, line: line) }
    }

    func testFrontCamera() {
        near(CameraPan.pan(target: [0, 0, 0], azimuthDegrees: 0, elevationDegrees: 0, dx: 10, dy: 0, unitsPerPoint: 0.1), [-1, 0, 0])
        near(CameraPan.pan(target: [0, 0, 0], azimuthDegrees: 0, elevationDegrees: 0, dx: 0, dy: 10, unitsPerPoint: 0.1), [0, 1, 0])
        near(CameraPan.pan(target: [1, 2, 3], azimuthDegrees: 0, elevationDegrees: 0, dx: -10, dy: -10, unitsPerPoint: 0.1), [2, 1, 3])
    }

    func testSideAndOverheadCamera() {
        near(CameraPan.pan(target: [0, 0, 0], azimuthDegrees: 90, elevationDegrees: 0, dx: 10, dy: 0, unitsPerPoint: 0.1), [0, 0, 1])
        let top = CameraPan.pan(target: [0, 0, 0], azimuthDegrees: 0, elevationDegrees: 120, dx: 0, dy: 10, unitsPerPoint: 1)
        XCTAssertEqual(top[1], 10 * cos(89 * Double.pi / 180), accuracy: 1e-9)
        XCTAssertEqual(top[2], -10 * sin(89 * Double.pi / 180), accuracy: 1e-9)
        near(CameraPan.pan(target: [1, 2], azimuthDegrees: 0, elevationDegrees: 0, dx: 5, dy: 5, unitsPerPoint: 1), [1, 2])
    }
}
