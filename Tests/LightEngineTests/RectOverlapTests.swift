import XCTest
@testable import LightEngine

final class RectOverlapTests: XCTestCase {
    func testOverlap() {
        XCTAssertTrue(RectOverlap.overlaps([0, 0, 10, 10], [5, 5, 10, 10]))
        XCTAssertTrue(RectOverlap.overlaps([0, 0, 10, 10], [2, 2, 2, 2]))
        XCTAssertTrue(RectOverlap.overlaps([5, 5, 10, 10], [0, 0, 10, 10]))
    }

    func testNoOverlap() {
        XCTAssertFalse(RectOverlap.overlaps([0, 0, 10, 10], [10, 0, 5, 5]))
        XCTAssertFalse(RectOverlap.overlaps([0, 0, 10, 10], [0, 20, 5, 5]))
        XCTAssertFalse(RectOverlap.overlaps([0, 0, 10], [0, 0, 5, 5]))
    }
}
