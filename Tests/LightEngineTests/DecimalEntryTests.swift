import XCTest
@testable import LightEngine

final class DecimalEntryTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(DecimalEntry.parse("3,5"), 3.5)
        XCTAssertEqual(DecimalEntry.parse("3.5"), 3.5)
        XCTAssertEqual(DecimalEntry.parse(" -2 "), -2)
        XCTAssertEqual(DecimalEntry.parse(".5"), 0.5)
        XCTAssertEqual(DecimalEntry.parse("12"), 12)
        XCTAssertNil(DecimalEntry.parse("1,5.2"))
        XCTAssertNil(DecimalEntry.parse("1e3"))
        XCTAssertNil(DecimalEntry.parse("+3"))
        XCTAssertNil(DecimalEntry.parse("2-"))
        XCTAssertNil(DecimalEntry.parse("-"))
        XCTAssertNil(DecimalEntry.parse(""))
    }
}
