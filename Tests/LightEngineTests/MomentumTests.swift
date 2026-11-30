import XCTest
@testable import LightEngine

final class MomentumTests: XCTestCase {
    func testVelocityAndDistance() {
        XCTAssertEqual(Momentum.velocity(initial: 1000, decay: 2, after: 0), 1000, accuracy: 1e-9)
        XCTAssertEqual(Momentum.velocity(initial: 1000, decay: log(2), after: 1), 500, accuracy: 1e-9)
        XCTAssertEqual(Momentum.velocity(initial: -400, decay: log(2), after: 2), -100, accuracy: 1e-9)
        XCTAssertEqual(Momentum.velocity(initial: 300, decay: 0, after: 5), 300, accuracy: 1e-9)
        XCTAssertEqual(Momentum.distance(initial: 1000, decay: log(2), after: 1), 500 / log(2), accuracy: 1e-9)
        XCTAssertEqual(Momentum.distance(initial: 300, decay: 0, after: 2), 600, accuracy: 1e-9)
        XCTAssertEqual(Momentum.distance(initial: 300, decay: 1, after: -3), 0, accuracy: 1e-9)
    }

    func testStopTime() {
        XCTAssertEqual(Momentum.stopTime(initial: 1024, decay: log(2))!, 10, accuracy: 1e-9)
        XCTAssertEqual(Momentum.stopTime(initial: -80, decay: log(2), minSpeed: 10)!, 3, accuracy: 1e-9)
        XCTAssertEqual(Momentum.stopTime(initial: 0.5, decay: 3), 0)
        XCTAssertNil(Momentum.stopTime(initial: 100, decay: 0))
    }
}
