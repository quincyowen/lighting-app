import XCTest
@testable import LightEngine

final class IdleDimTests: XCTestCase {
    func testFactor() {
        XCTAssertEqual(IdleDim.factor(now: 100, lastActivity: 50, after: 60, fade: 10, standby: 0.2), 1)
        XCTAssertEqual(IdleDim.factor(now: 115, lastActivity: 50, after: 60, fade: 10, standby: 0.2), 0.6, accuracy: 1e-9)
        XCTAssertEqual(IdleDim.factor(now: 200, lastActivity: 50, after: 60, fade: 10, standby: 0.2), 0.2, accuracy: 1e-9)
        XCTAssertEqual(IdleDim.factor(now: 111, lastActivity: 50, after: 60, fade: 0, standby: 0.2), 0.2, accuracy: 1e-9)
        XCTAssertEqual(IdleDim.factor(now: 200, lastActivity: 50, after: 60, fade: 10, standby: -3), 0)
        XCTAssertEqual(IdleDim.factor(now: 40, lastActivity: 50, after: 60, fade: 10, standby: 0.2), 1)
    }
}
