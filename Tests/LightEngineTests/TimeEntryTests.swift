import XCTest
@testable import LightEngine

final class TimeEntryTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(TimeEntry.parse("2.5"), 2.5)
        XCTAssertEqual(TimeEntry.parse(" 2.5s "), 2.5)
        XCTAssertEqual(TimeEntry.parse("1:30"), 90)
        XCTAssertEqual(TimeEntry.parse("1:02:03"), 3723)
        XCTAssertEqual(TimeEntry.parse("0"), 0)
        XCTAssertNil(TimeEntry.parse(""))
        XCTAssertNil(TimeEntry.parse("abc"))
        XCTAssertNil(TimeEntry.parse("-1"))
        XCTAssertNil(TimeEntry.parse("1:"))
        XCTAssertNil(TimeEntry.parse("1:2:3:4"))
    }

    func testFormat() {
        XCTAssertEqual(TimeEntry.format(2), "2s")
        XCTAssertEqual(TimeEntry.format(2.5), "2.5s")
        XCTAssertEqual(TimeEntry.format(90), "1:30")
        XCTAssertEqual(TimeEntry.format(3723), "62:03")
    }
}
