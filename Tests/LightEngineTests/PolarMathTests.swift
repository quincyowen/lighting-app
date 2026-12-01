import XCTest
@testable import LightEngine

final class PolarMathTests: XCTestCase {
    func testPolar() {
        let p = PolarMath.point(angle: 90, radius: 0.25)
        XCTAssertEqual(p[0], 0.5, accuracy: 1e-12)
        XCTAssertEqual(p[1], 0.75, accuracy: 1e-12)
        let q = PolarMath.point(angle: 180, radius: 2, centerX: 0, centerY: 0)
        XCTAssertEqual(q[0], -2, accuracy: 1e-12)
        XCTAssertEqual(PolarMath.angle(fromX: 0, fromY: 0, toX: 0, toY: -1), 270, accuracy: 1e-12)
        XCTAssertEqual(PolarMath.angle(fromX: 1, fromY: 1, toX: 2, toY: 2), 45, accuracy: 1e-12)
        XCTAssertEqual(PolarMath.angle(fromX: 1, fromY: 1, toX: 1, toY: 1), 0)
        XCTAssertEqual(PolarMath.distance(fromX: 0, fromY: 0, toX: 3, toY: 4), 5)
    }
}
