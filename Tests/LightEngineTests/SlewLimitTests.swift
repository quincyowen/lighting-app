import XCTest
@testable import LightEngine

final class SlewLimitTests: XCTestCase {
    func testStep() {
        XCTAssertEqual(SlewLimit.step(current: 0, target: 1, maxPerSecond: 0.5, dt: 0.5), 0.25, accuracy: 1e-9)
        XCTAssertEqual(SlewLimit.step(current: 1, target: 0, maxPerSecond: 0.5, dt: 0.5), 0.75, accuracy: 1e-9)
        XCTAssertEqual(SlewLimit.step(current: 0.9, target: 1, maxPerSecond: 0.5, dt: 0.5), 1, accuracy: 1e-9)
        XCTAssertEqual(SlewLimit.step(current: 0.2, target: 0.8, maxPerSecond: 0, dt: 0.1), 0.8)
        XCTAssertEqual(SlewLimit.step(current: 0.2, target: 0.8, maxPerSecond: 1, dt: -1), 0.2)
    }

    func testStepAll() {
        let out = SlewLimit.stepAll(current: ["Pan": 0, "Tilt": 1, "Old": 0.3], target: ["Pan": 1, "Tilt": 0.9, "Zoom": 0.4], maxPerSecond: 1, dt: 0.25)
        XCTAssertEqual(Set(out.keys), ["Pan", "Tilt", "Zoom"])
        XCTAssertEqual(out["Pan"]!, 0.25, accuracy: 1e-9)
        XCTAssertEqual(out["Tilt"]!, 0.9, accuracy: 1e-9)
        XCTAssertEqual(out["Zoom"]!, 0.4, accuracy: 1e-9)
    }

    func testTime() {
        XCTAssertEqual(SlewLimit.timeToReach(current: 0.2, target: 0.8, maxPerSecond: 0.3), 2, accuracy: 1e-9)
        XCTAssertEqual(SlewLimit.timeToReach(current: 0.2, target: 0.8, maxPerSecond: 0), 0)
    }
}
