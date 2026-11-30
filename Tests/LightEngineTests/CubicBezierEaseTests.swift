import XCTest
@testable import LightEngine

final class CubicBezierEaseTests: XCTestCase {
    func testCurves() {
        XCTAssertEqual(CubicBezierEase.value(t: 0.3, x1: 0, y1: 0, x2: 1, y2: 1), 0.3, accuracy: 1e-9)
        XCTAssertEqual(CubicBezierEase.value(t: 0.5, x1: 0.25, y1: 0.1, x2: 0.25, y2: 1), 0.8024033877, accuracy: 1e-6)
        XCTAssertEqual(CubicBezierEase.value(t: 0.5, x1: 0.42, y1: 0, x2: 0.58, y2: 1), 0.5, accuracy: 1e-9)
        XCTAssertEqual(CubicBezierEase.value(t: 0.25, x1: 0.42, y1: 0, x2: 1, y2: 1), 0.0934, accuracy: 1e-3)
        XCTAssertEqual(CubicBezierEase.value(t: 0, x1: 0.3, y1: 2, x2: 0.7, y2: -1), 0)
        XCTAssertEqual(CubicBezierEase.value(t: 1.5, x1: 0.3, y1: 2, x2: 0.7, y2: -1), 1)
        XCTAssertEqual(CubicBezierEase.value(t: 0.5, x1: -3, y1: 0, x2: 5, y2: 1), 0.5, accuracy: 1e-9)
    }

    func testPresets() {
        XCTAssertEqual(CubicBezierEase.preset("ease"), [0.25, 0.1, 0.25, 1])
        XCTAssertEqual(CubicBezierEase.preset("ease-out"), [0, 0, 0.58, 1])
        XCTAssertNil(CubicBezierEase.preset("Ease"))
    }
}
