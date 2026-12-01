import XCTest
@testable import LightEngine

final class PathSimplifyTests: XCTestCase {
    private func pts(_ v: [[Double]]) -> [PathPoint] { v.map { PathPoint(x: $0[0], y: $0[1]) } }
    private func xy(_ p: [PathPoint]) -> [[Double]] { p.map { [$0.x, $0.y] } }

    func testDistance() {
        XCTAssertEqual(PathSimplify.distance(PathPoint(x: 1, y: 1), PathPoint(x: 0, y: 0), PathPoint(x: 2, y: 0)), 1, accuracy: 1e-12)
        XCTAssertEqual(PathSimplify.distance(PathPoint(x: 3, y: 4), PathPoint(x: 0, y: 0), PathPoint(x: 0, y: 0)), 5, accuracy: 1e-12)
    }

    func testSimplify() {
        let path = pts([[0, 0], [1, 0.1], [2, -0.1], [3, 5], [4, 6], [5, 7], [6, 8.1], [7, 9]])
        XCTAssertEqual(xy(PathSimplify.simplify(path, tolerance: 0.5)), [[0, 0], [2, -0.1], [3, 5], [7, 9]])
        XCTAssertEqual(xy(PathSimplify.simplify(path, tolerance: 10)), [[0, 0], [7, 9]])
        XCTAssertEqual(xy(PathSimplify.simplify(path, tolerance: 0.05)), [[0, 0], [1, 0.1], [2, -0.1], [3, 5], [6, 8.1], [7, 9]])
        XCTAssertEqual(xy(PathSimplify.simplify(pts([[0, 0], [1, 1], [0, 0]]), tolerance: 0.5)), [[0, 0], [1, 1], [0, 0]])
        XCTAssertEqual(xy(PathSimplify.simplify(pts([[0, 0], [5, 0.2], [10, 0]]), tolerance: 0.5)), [[0, 0], [10, 0]])
        XCTAssertEqual(xy(PathSimplify.simplify(pts([[0, 0], [5, 0.2], [10, 0]]), tolerance: 0.1)), [[0, 0], [5, 0.2], [10, 0]])
        XCTAssertEqual(PathSimplify.simplify(pts([[1, 2]]), tolerance: 1).count, 1)
    }
}
