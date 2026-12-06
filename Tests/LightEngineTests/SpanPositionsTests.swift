import XCTest
@testable import LightEngine

final class SpanPositionsTests: XCTestCase {
    func testBetween() {
        XCTAssertEqual(SpanPositions.between(count: 3, start: 0, end: 10), [0, 5, 10])
        XCTAssertEqual(SpanPositions.between(count: 1, start: 2, end: 4), [3])
        XCTAssertEqual(SpanPositions.between(count: 4, start: 6, end: 0), [6, 4, 2, 0])
        XCTAssertEqual(SpanPositions.between(count: 0, start: 0, end: 1), [])
    }

    func testCentered() {
        XCTAssertEqual(SpanPositions.centered(count: 3, gap: 2, center: 0), [-2, 0, 2])
        XCTAssertEqual(SpanPositions.centered(count: 2, gap: 1, center: 5), [4.5, 5.5])
        XCTAssertEqual(SpanPositions.centered(count: 1, gap: 9, center: 1), [1])
    }
}
