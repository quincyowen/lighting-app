import XCTest
@testable import LightEngine

final class JoystickMoveTests: XCTestCase {
    func testDeadZone() {
        XCTAssertEqual(JoystickMove.deadZone(0.05, threshold: 0.1), 0)
        XCTAssertEqual(JoystickMove.deadZone(-0.05, threshold: 0.1), 0)
        XCTAssertEqual(JoystickMove.deadZone(-0.5, threshold: 0.1), -0.5)
    }

    func testStep() {
        XCTAssertEqual(JoystickMove.step(pan: 0.5, tilt: 0.5, x: 1, y: -0.5, speed: 0.5, dt: 0.5, threshold: 0.1), [0.75, 0.375])
        XCTAssertEqual(JoystickMove.step(pan: 0.5, tilt: 0.5, x: 0.05, y: 0.05, speed: 1, dt: 1, threshold: 0.1), [0.5, 0.5])
        XCTAssertEqual(JoystickMove.step(pan: 0.9, tilt: 0.1, x: 1, y: -1, speed: 1, dt: 1, threshold: 0.1), [1, 0])
    }
}
