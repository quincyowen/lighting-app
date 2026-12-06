import XCTest
@testable import LightEngine

final class OrbitCameraTests: XCTestCase {
    private func close(_ p: OrbitPoint, _ x: Double, _ y: Double, _ z: Double, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(p.x, x, accuracy: 1e-9, file: file, line: line)
        XCTAssertEqual(p.y, y, accuracy: 1e-9, file: file, line: line)
        XCTAssertEqual(p.z, z, accuracy: 1e-9, file: file, line: line)
    }

    func testPositions() {
        close(OrbitCamera.position(azimuthDegrees: 0, elevationDegrees: 0, radius: 10), 0, 0, 10)
        close(OrbitCamera.position(azimuthDegrees: 90, elevationDegrees: 0, radius: 10), 10, 0, 0)
        close(OrbitCamera.position(azimuthDegrees: 180, elevationDegrees: 30, radius: 2), 0, 1, -2 * cos(Double.pi / 6))
    }

    func testClamps() {
        let r = 89 * Double.pi / 180
        close(OrbitCamera.position(azimuthDegrees: 0, elevationDegrees: 90, radius: 10), 0, 10 * sin(r), 10 * cos(r))
        close(OrbitCamera.position(azimuthDegrees: 0, elevationDegrees: 0, radius: 0), 0, 0, 0.1)
        XCTAssertEqual(OrbitCamera.clampedElevation(-120), -89)
        XCTAssertEqual(OrbitCamera.clampedElevation(45), 45)
    }
}
