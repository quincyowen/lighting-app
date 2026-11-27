import XCTest
@testable import LightEngine

final class PadGridTests: XCTestCase {
    func testCell() {
        XCTAssertEqual(PadGrid.cell(x: 0, y: 0, cols: 4, rows: 2), PadCell(col: 0, row: 0))
        XCTAssertEqual(PadGrid.cell(x: 1, y: 1, cols: 4, rows: 2), PadCell(col: 3, row: 1))
        XCTAssertEqual(PadGrid.cell(x: 0.5, y: 0.49, cols: 4, rows: 2), PadCell(col: 2, row: 0))
        XCTAssertEqual(PadGrid.cell(x: -0.2, y: 1.7, cols: 4, rows: 2), PadCell(col: 0, row: 1))
        XCTAssertEqual(PadGrid.index(PadCell(col: 3, row: 1), cols: 4), 7)
    }

    func testBrush() {
        XCTAssertEqual(PadGrid.brush(x: 0.125, y: 0.25, radius: 0.25, cols: 4, rows: 2), [1, 0, 0, 0, 0, 0, 0, 0])
        XCTAssertEqual(PadGrid.brush(x: 0.125, y: 0.25, radius: 0.5, cols: 4, rows: 2), [1, 0.5, 0, 0, 0, 0, 0, 0])
        XCTAssertEqual(PadGrid.brush(x: 0.9, y: 0.9, radius: 0, cols: 4, rows: 2), [0, 0, 0, 0, 0, 0, 0, 1])
    }

    func testStroke() {
        let points = [PadPoint(x: 0.125, y: 0.25), PadPoint(x: 0.875, y: 0.75)]
        XCTAssertEqual(PadGrid.stroke(points, radius: 0.5, cols: 4, rows: 2), [1, 0.5, 0, 0, 0, 0, 0.5, 1])
        XCTAssertEqual(PadGrid.stroke([], radius: 0.5, cols: 2, rows: 2), [0, 0, 0, 0])
    }
}
