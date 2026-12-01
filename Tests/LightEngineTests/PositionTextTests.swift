import XCTest
@testable import LightEngine

final class PositionTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(PositionText.text(index: 2, count: 12), "3 of 12")
        XCTAssertEqual(PositionText.text(index: 0, count: 1), "1 of 1")
        XCTAssertEqual(PositionText.text(index: 12, count: 12), "- of 12")
        XCTAssertEqual(PositionText.text(index: -1, count: 4), "- of 4")
        XCTAssertEqual(PositionText.text(index: 0, count: 0), "0 of 0")
    }
}
