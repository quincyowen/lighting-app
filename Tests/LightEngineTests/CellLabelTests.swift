import XCTest
@testable import LightEngine

final class CellLabelTests: XCTestCase {
    func testColumn() {
        XCTAssertEqual(CellLabel.column(0), "A")
        XCTAssertEqual(CellLabel.column(25), "Z")
        XCTAssertEqual(CellLabel.column(26), "AA")
        XCTAssertEqual(CellLabel.column(27), "AB")
        XCTAssertEqual(CellLabel.column(701), "ZZ")
        XCTAssertEqual(CellLabel.column(702), "AAA")
        XCTAssertEqual(CellLabel.column(-1), "")
    }

    func testCell() {
        XCTAssertEqual(CellLabel.cell(row: 0, col: 2), "C1")
        XCTAssertEqual(CellLabel.cell(row: 11, col: 26), "AA12")
        XCTAssertEqual(CellLabel.cell(row: -1, col: 0), "")
    }
}
