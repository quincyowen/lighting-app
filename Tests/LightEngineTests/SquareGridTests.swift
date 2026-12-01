import XCTest
@testable import LightEngine

final class SquareGridTests: XCTestCase {
    func testSize() {
        XCTAssertEqual(SquareGrid.size(count: 1), [1, 1])
        XCTAssertEqual(SquareGrid.size(count: 5), [3, 2])
        XCTAssertEqual(SquareGrid.size(count: 9), [3, 3])
        XCTAssertEqual(SquareGrid.size(count: 10), [4, 3])
        XCTAssertEqual(SquareGrid.size(count: 0), [0, 0])
    }

    func testCell() {
        XCTAssertEqual(SquareGrid.cell(index: 4, count: 5), [1, 1])
        XCTAssertEqual(SquareGrid.cell(index: 9, count: 10), [1, 2])
        XCTAssertNil(SquareGrid.cell(index: 5, count: 5))
        XCTAssertNil(SquareGrid.cell(index: -1, count: 5))
    }
}
