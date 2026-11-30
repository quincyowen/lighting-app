import XCTest
@testable import LightEngine

final class TrussHangTests: XCTestCase {
    func testPositions() {
        XCTAssertEqual(TrussHang.positions(length: 10, count: 5, margin: 1), [1, 3, 5, 7, 9])
        XCTAssertEqual(TrussHang.positions(length: 10, count: 1, margin: 1), [5])
        XCTAssertEqual(TrussHang.positions(length: 2, count: 3, margin: 1), [1, 1, 1])
        XCTAssertEqual(TrussHang.positions(length: 10, count: 0, margin: 1), [])
    }

    func testSpacing() {
        XCTAssertEqual(TrussHang.spacing(length: 10, count: 5, margin: 1), 2)
        XCTAssertEqual(TrussHang.spacing(length: 10, count: 1, margin: 1), 0)
        XCTAssertEqual(TrussHang.spacing(length: 1, count: 3, margin: 1), 0)
    }

    func testMaxCount() {
        XCTAssertEqual(TrussHang.maxCount(length: 10, margin: 1, minSpacing: 2), 5)
        XCTAssertEqual(TrussHang.maxCount(length: 10, margin: 1, minSpacing: 0.3), 27)
        XCTAssertEqual(TrussHang.maxCount(length: 2, margin: 1, minSpacing: 2), 1)
        XCTAssertEqual(TrussHang.maxCount(length: 1, margin: 1, minSpacing: 2), 0)
        XCTAssertEqual(TrussHang.maxCount(length: 10, margin: 1, minSpacing: 0), 0)
    }
}
