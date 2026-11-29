import XCTest
@testable import LightEngine

final class VelocityCurveTests: XCTestCase {
    func testCurves() {
        XCTAssertEqual(VelocityCurve.linear.apply(velocity: 127), 1)
        XCTAssertEqual(VelocityCurve.linear.apply(velocity: 200), 1)
        XCTAssertEqual(VelocityCurve.linear.apply(velocity: -5), 0)
        XCTAssertEqual(VelocityCurve.soft.apply(velocity: 32), (32.0 / 127).squareRoot(), accuracy: 1e-12)
        XCTAssertEqual(VelocityCurve.hard.apply(velocity: 64), (64.0 / 127) * (64.0 / 127), accuracy: 1e-12)
        XCTAssertEqual(VelocityCurve.fixed.apply(velocity: 1), 1)
        XCTAssertEqual(VelocityCurve.fixed.apply(velocity: 0), 0)
        XCTAssertEqual(VelocityCurve(rawValue: "soft"), .soft)
    }
}
