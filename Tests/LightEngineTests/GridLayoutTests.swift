import XCTest
@testable import LightEngine

final class GridLayoutTests: XCTestCase {
    func testCellAndIndex() {
        XCTAssertEqual(GridLayout.cell(index: 0, columns: 4), [0, 0])
        XCTAssertEqual(GridLayout.cell(index: 9, columns: 4), [2, 1])
        XCTAssertEqual(GridLayout.cell(index: 3, columns: 0), [3, 0])
        XCTAssertEqual(GridLayout.index(row: 2, column: 1, columns: 4), 9)
    }

    func testRows() {
        XCTAssertEqual(GridLayout.rows(count: 9, columns: 4), 3)
        XCTAssertEqual(GridLayout.rows(count: 8, columns: 4), 2)
        XCTAssertEqual(GridLayout.rows(count: 0, columns: 4), 0)
    }
}
