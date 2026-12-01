import XCTest
@testable import LightEngine

final class LabelPlacementTests: XCTestCase {
    func testPlacement() {
        XCTAssertEqual(LabelPlacement.place(points: [[0, 0], [100, 0]], size: [30, 10], gap: 2), [0, 0])
        XCTAssertEqual(LabelPlacement.place(points: [[0, 0], [20, 0]], size: [30, 10], gap: 6), [0, 2])
        XCTAssertEqual(LabelPlacement.place(points: [[0, 0], [20, 0], [20, 0.5]], size: [30, 10], gap: 6), [0, 2, 3])
        XCTAssertEqual(LabelPlacement.place(points: [[0, 0], [20, 0]], size: [30, 10], gap: 2), [0, -1])
        XCTAssertEqual(LabelPlacement.place(points: [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0]], size: [30, 10], gap: 6), [0, 1, 2, 3, -1])
        XCTAssertEqual(LabelPlacement.place(points: [[0, 0], [64, 0]], size: [30, 10], gap: 2), [0, 0])
    }

    func testInvalid() {
        XCTAssertEqual(LabelPlacement.place(points: [[0, 0], [1]], size: [30, 10], gap: 2), [0, -1])
        XCTAssertEqual(LabelPlacement.place(points: [[0, 0], [5, 5]], size: [30], gap: 2), [-1, -1])
        XCTAssertEqual(LabelPlacement.place(points: [], size: [30, 10], gap: 2), [])
    }
}
