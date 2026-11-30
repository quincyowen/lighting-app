import XCTest
@testable import LightEngine

final class VisibleRangeTests: XCTestCase {
    func testRows() {
        XCTAssertEqual(VisibleRange.rows(count: 1000, rowHeight: 20, offset: 0, height: 100, overscan: 0), 0..<5)
        XCTAssertEqual(VisibleRange.rows(count: 1000, rowHeight: 20, offset: 30, height: 100, overscan: 2), 0..<9)
        XCTAssertEqual(VisibleRange.rows(count: 1000, rowHeight: 20, offset: 200, height: 100, overscan: 3), 7..<18)
        XCTAssertEqual(VisibleRange.rows(count: 12, rowHeight: 20, offset: 200, height: 100, overscan: 1), 9..<12)
        XCTAssertEqual(VisibleRange.rows(count: 12, rowHeight: 20, offset: 5000, height: 100, overscan: 1), 12..<12)
        XCTAssertEqual(VisibleRange.rows(count: 10, rowHeight: 20, offset: -50, height: 30, overscan: -4), 0..<2)
        XCTAssertEqual(VisibleRange.rows(count: 0, rowHeight: 20, offset: 0, height: 100, overscan: 1), 0..<0)
        XCTAssertEqual(VisibleRange.rows(count: 10, rowHeight: 0, offset: 0, height: 100, overscan: 1), 0..<0)
    }

    func testReveal() {
        XCTAssertEqual(VisibleRange.offsetToReveal(row: 2, rowHeight: 20, offset: 100, height: 100), 40)
        XCTAssertEqual(VisibleRange.offsetToReveal(row: 10, rowHeight: 20, offset: 100, height: 100), 120)
        XCTAssertEqual(VisibleRange.offsetToReveal(row: 6, rowHeight: 20, offset: 100, height: 100), 100)
        XCTAssertEqual(VisibleRange.offsetToReveal(row: 6, rowHeight: 0, offset: 77, height: 100), 77)
    }
}
