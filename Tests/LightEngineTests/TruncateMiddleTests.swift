import XCTest
@testable import LightEngine

final class TruncateMiddleTests: XCTestCase {
    func testText() {
        XCTAssertEqual(TruncateMiddle.text("Front Wash Left", limit: 9), "Fron…Left")
        XCTAssertEqual(TruncateMiddle.text("Front Wash Left", limit: 10), "Front…Left")
        XCTAssertEqual(TruncateMiddle.text("Spot", limit: 10), "Spot")
        XCTAssertEqual(TruncateMiddle.text("Spot", limit: 4), "Spot")
        XCTAssertEqual(TruncateMiddle.text("ABCDEFG", limit: 4), "AB…G")
        XCTAssertEqual(TruncateMiddle.text("ABC", limit: 2), "A…")
        XCTAssertEqual(TruncateMiddle.text("ABC", limit: 1), "…")
        XCTAssertEqual(TruncateMiddle.text("ABC", limit: 0), "")
        XCTAssertEqual(TruncateMiddle.text("", limit: 0), "")
    }
}
