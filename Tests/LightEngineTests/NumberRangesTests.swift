import XCTest
@testable import LightEngine

final class NumberRangesTests: XCTestCase {
    func testFormat() {
        XCTAssertEqual(NumberRanges.format([5, 1, 2, 3, 8, 7, 2]), "1-3, 5, 7-8")
        XCTAssertEqual(NumberRanges.format([4]), "4")
        XCTAssertEqual(NumberRanges.format([]), "")
    }

    func testParse() {
        XCTAssertEqual(NumberRanges.parse("1-3, 5, 7-8"), [1, 2, 3, 5, 7, 8])
        XCTAssertEqual(NumberRanges.parse(" 3 , 1 "), [1, 3])
        XCTAssertEqual(NumberRanges.parse("2-2"), [2])
        XCTAssertEqual(NumberRanges.parse(""), [])
        XCTAssertNil(NumberRanges.parse("1,,2"))
        XCTAssertNil(NumberRanges.parse("5-3"))
        XCTAssertNil(NumberRanges.parse("a"))
        XCTAssertNil(NumberRanges.parse("-3"))
    }
}
