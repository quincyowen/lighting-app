import XCTest
@testable import LightEngine

final class PlotArrangeTests: XCTestCase {
    func testDistribute() {
        XCTAssertEqual(PlotArrange.distribute([0, 10, 3]), [0, 10, 5])
        let spread = PlotArrange.distribute([4, 0, 8, 1])
        let expected = [16.0 / 3, 0, 8, 8.0 / 3]
        XCTAssertEqual(spread.count, 4)
        for i in 0..<4 { XCTAssertEqual(spread[i], expected[i], accuracy: 1e-9) }
        XCTAssertEqual(PlotArrange.distribute([2, 1]), [2, 1])
        XCTAssertEqual(PlotArrange.distribute([5, 5, 5]), [5, 5, 5])
    }

    func testAlign() {
        XCTAssertEqual(PlotArrange.align([3, 1, 9], to: "min"), [1, 1, 1])
        XCTAssertEqual(PlotArrange.align([3, 1, 9], to: "max"), [9, 9, 9])
        XCTAssertEqual(PlotArrange.align([3, 1, 9], to: "center"), [5, 5, 5])
        XCTAssertEqual(PlotArrange.align([3, 1], to: "left"), [3, 1])
        XCTAssertEqual(PlotArrange.align([], to: "min"), [])
    }
}
