import XCTest
@testable import LightEngine

final class SpringFollowTests: XCTestCase {
    func testStep() {
        var s = SpringFollow(position: 0)
        XCTAssertEqual(s.velocity, 0)
        s.step(target: 1, stiffness: 100, damping: 20, dt: 0.01)
        XCTAssertEqual(s.position, 0.01, accuracy: 1e-12)
        XCTAssertEqual(s.velocity, 1.0, accuracy: 1e-12)
        s.step(target: 1, stiffness: 100, damping: 20, dt: 0.01)
        XCTAssertEqual(s.position, 0.0279, accuracy: 1e-12)
        XCTAssertEqual(s.velocity, 1.79, accuracy: 1e-12)
        s.step(target: 1, stiffness: 100, damping: 20, dt: 0)
        XCTAssertEqual(s.position, 0.0279, accuracy: 1e-12)
    }

    func testSettle() {
        var a = SpringFollow(position: 0)
        XCTAssertEqual(a.settle(target: 1, stiffness: 100, damping: 20, dt: 0.01, maxSteps: 1000), 128)
        XCTAssertEqual(a.position, 1, accuracy: 0.001)
        var b = SpringFollow(position: 0)
        XCTAssertEqual(b.settle(target: 1, stiffness: 100, damping: 2, dt: 0.01, maxSteps: 1000), 690)
        var c = SpringFollow(position: 0)
        XCTAssertEqual(c.settle(target: 1, stiffness: 100, damping: 20, dt: 0.01, maxSteps: 10), 10)
        var d = SpringFollow(position: 1)
        XCTAssertEqual(d.settle(target: 1, stiffness: 100, damping: 20, dt: 0.01, maxSteps: 10), 0)
    }
}
