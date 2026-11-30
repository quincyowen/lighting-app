import XCTest
@testable import LightEngine

final class NumberGroupingTests: XCTestCase {
    func testGrouped() {
        XCTAssertEqual(NumberGrouping.grouped(0), "0")
        XCTAssertEqual(NumberGrouping.grouped(999), "999")
        XCTAssertEqual(NumberGrouping.grouped(1000), "1,000")
        XCTAssertEqual(NumberGrouping.grouped(1234567), "1,234,567")
        XCTAssertEqual(NumberGrouping.grouped(-1000), "-1,000")
        XCTAssertEqual(NumberGrouping.grouped(-12), "-12")
        XCTAssertEqual(NumberGrouping.grouped(100000), "100,000")
    }
}
