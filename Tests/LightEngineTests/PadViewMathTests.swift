import XCTest
@testable import LightEngine

final class PadViewMathTests: XCTestCase {
    func testNormalized() {
        XCTAssertEqual(PadViewMath.normalized(x: 50, y: 25, width: 200, height: 100), [0.25, 0.25])
        XCTAssertEqual(PadViewMath.normalized(x: -10, y: 150, width: 200, height: 100), [0, 1])
        XCTAssertEqual(PadViewMath.normalized(x: 10, y: 10, width: 0, height: 100), [0, 0])
    }

    func testCellRect() {
        XCTAssertEqual(PadViewMath.cellRect(col: 1, row: 0, cols: 4, rows: 2, width: 200, height: 100, gap: 4), [52, 2, 46, 46])
        XCTAssertEqual(PadViewMath.cellRect(col: 3, row: 1, cols: 4, rows: 2, width: 200, height: 100, gap: 0), [150, 50, 50, 50])
        XCTAssertEqual(PadViewMath.cellRect(col: 0, row: 0, cols: 4, rows: 2, width: 200, height: 100, gap: 60), [30, 30, 0, 0])
    }

    func testCellAt() {
        XCTAssertEqual(PadViewMath.cellAt(x: 199, y: 99, cols: 4, rows: 2, width: 200, height: 100), 7)
        XCTAssertEqual(PadViewMath.cellAt(x: 60, y: 10, cols: 4, rows: 2, width: 200, height: 100), 1)
        XCTAssertEqual(PadViewMath.cellAt(x: 500, y: 500, cols: 4, rows: 2, width: 200, height: 100), 7)
        XCTAssertEqual(PadViewMath.cellAt(x: -5, y: -5, cols: 4, rows: 2, width: 200, height: 100), 0)
    }
}
