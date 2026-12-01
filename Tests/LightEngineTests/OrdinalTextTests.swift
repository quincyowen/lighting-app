import XCTest
@testable import LightEngine

final class OrdinalTextTests: XCTestCase {
    func testOrdinal() {
        XCTAssertEqual(OrdinalText.ordinal(1), "1st")
        XCTAssertEqual(OrdinalText.ordinal(2), "2nd")
        XCTAssertEqual(OrdinalText.ordinal(3), "3rd")
        XCTAssertEqual(OrdinalText.ordinal(4), "4th")
        XCTAssertEqual(OrdinalText.ordinal(11), "11th")
        XCTAssertEqual(OrdinalText.ordinal(12), "12th")
        XCTAssertEqual(OrdinalText.ordinal(13), "13th")
        XCTAssertEqual(OrdinalText.ordinal(21), "21st")
        XCTAssertEqual(OrdinalText.ordinal(102), "102nd")
        XCTAssertEqual(OrdinalText.ordinal(111), "111th")
        XCTAssertEqual(OrdinalText.ordinal(0), "0th")
        XCTAssertEqual(OrdinalText.ordinal(-1), "-1st")
    }
}
