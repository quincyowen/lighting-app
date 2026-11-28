import XCTest
@testable import LightEngine

final class LassoSelectTests: XCTestCase {
    let square: [[Double]] = [[0, 0], [10, 0], [10, 10], [0, 10]]

    func testContains() {
        XCTAssertTrue(LassoSelect.contains(polygon: square, x: 5, y: 5))
        XCTAssertFalse(LassoSelect.contains(polygon: square, x: 15, y: 5))
        XCTAssertFalse(LassoSelect.contains(polygon: square, x: -1, y: 5))
        let triangle: [[Double]] = [[0, 0], [10, 0], [0, 10]]
        XCTAssertTrue(LassoSelect.contains(polygon: triangle, x: 2, y: 2))
        XCTAssertFalse(LassoSelect.contains(polygon: triangle, x: 8, y: 8))
        XCTAssertFalse(LassoSelect.contains(polygon: [[0, 0], [10, 10]], x: 5, y: 5))
    }

    func testSelect() {
        XCTAssertEqual(LassoSelect.select(points: [[5, 5], [20, 20], [1, 9], [3]], polygon: square), [0, 2])
    }
}
