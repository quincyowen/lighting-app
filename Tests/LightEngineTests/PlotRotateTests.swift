import XCTest
@testable import LightEngine

final class PlotRotateTests: XCTestCase {
    func testAroundGivenPoint() {
        XCTAssertEqual(PlotRotate.rotated([[1, 0]], degrees: 90, center: [0, 0]), [[0, 1]])
        XCTAssertEqual(PlotRotate.rotated([[1, 1]], degrees: 180, center: [0, 0]), [[-1, -1]])
        XCTAssertEqual(PlotRotate.rotated([[3, 2]], degrees: -90, center: [2, 2]), [[2, 1]])
    }

    func testAroundCentroid() {
        XCTAssertEqual(PlotRotate.rotated([[0, 0], [2, 0]], degrees: 90, center: nil), [[1, -1], [1, 1]])
        XCTAssertEqual(PlotRotate.rotated([[0, 0, 9], [2, 0], [5]], degrees: 90, center: [1]), [[1, -1, 9], [1, 1], [5]])
    }

    func testRoundingAndEmpty() {
        XCTAssertEqual(PlotRotate.rotated([[1, 0]], degrees: 45, center: [0, 0]), [[0.707107, 0.707107]])
        XCTAssertEqual(PlotRotate.rotated([], degrees: 90, center: nil), [])
        XCTAssertEqual(PlotRotate.rotated([[4]], degrees: 90, center: nil), [[4]])
    }
}
