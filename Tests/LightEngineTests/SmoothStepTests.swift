import XCTest
@testable import LightEngine

final class SmoothStepTests: XCTestCase {
    func testCurve() {
        XCTAssertEqual(SmoothStep.value(edge0: 0, edge1: 1, x: 0.5), 0.5, accuracy: 1e-12)
        XCTAssertEqual(SmoothStep.value(edge0: 0, edge1: 1, x: 0.25), 0.15625, accuracy: 1e-12)
        XCTAssertEqual(SmoothStep.value(edge0: 10, edge1: 20, x: 15), 0.5, accuracy: 1e-12)
        XCTAssertEqual(SmoothStep.value(edge0: 0, edge1: 1, x: -3), 0, accuracy: 1e-12)
        XCTAssertEqual(SmoothStep.value(edge0: 0, edge1: 1, x: 3), 1, accuracy: 1e-12)
    }

    func testEqualEdges() {
        XCTAssertEqual(SmoothStep.value(edge0: 2, edge1: 2, x: 1), 0)
        XCTAssertEqual(SmoothStep.value(edge0: 2, edge1: 2, x: 2), 1)
        XCTAssertEqual(SmoothStep.value(edge0: 2, edge1: 2, x: 5), 1)
    }
}
