import XCTest
@testable import LightEngine

final class PiecewiseLinearTests: XCTestCase {
    func testValue() {
        let pts: [[Double]] = [[1, 1], [0, 0], [0.5, 0.2], [9]]
        XCTAssertEqual(PiecewiseLinear.value(at: -1, points: pts), 0)
        XCTAssertEqual(PiecewiseLinear.value(at: 0.25, points: pts), 0.1, accuracy: 1e-12)
        XCTAssertEqual(PiecewiseLinear.value(at: 0.5, points: pts), 0.2, accuracy: 1e-12)
        XCTAssertEqual(PiecewiseLinear.value(at: 0.75, points: pts), 0.6, accuracy: 1e-12)
        XCTAssertEqual(PiecewiseLinear.value(at: 2, points: pts), 1)
        XCTAssertEqual(PiecewiseLinear.value(at: 0.3, points: []), 0)
        XCTAssertEqual(PiecewiseLinear.value(at: 0.3, points: [[0.5, 0.7]]), 0.7)
    }
}
