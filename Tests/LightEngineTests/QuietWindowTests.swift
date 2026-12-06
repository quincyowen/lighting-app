import XCTest
@testable import LightEngine

final class QuietWindowTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(QuietWindow.parse("Sun 06:00-13:00"), WeekWindow(startMinute: 360, endMinute: 780))
        XCTAssertEqual(QuietWindow.parse("sat 22:00-02:00"), WeekWindow(startMinute: 9960, endMinute: 120))
        XCTAssertEqual(QuietWindow.parse("  Monday   9:00-9:30 "), WeekWindow(startMinute: 1980, endMinute: 2010))
        XCTAssertNil(QuietWindow.parse("xyz 06:00-07:00"))
        XCTAssertNil(QuietWindow.parse("Sun 25:00-26:00"))
        XCTAssertNil(QuietWindow.parse("Sun"))
        XCTAssertNil(QuietWindow.parse("Su 06:00-07:00"))
    }

    func testContains() {
        let svc = WeekWindow(startMinute: 360, endMinute: 780)
        XCTAssertTrue(QuietWindow.contains(svc, minute: 400))
        XCTAssertFalse(QuietWindow.contains(svc, minute: 780))
        XCTAssertFalse(QuietWindow.contains(svc, minute: 359))
        let wrap = WeekWindow(startMinute: 9960, endMinute: 120)
        XCTAssertTrue(QuietWindow.contains(wrap, minute: 10000))
        XCTAssertTrue(QuietWindow.contains(wrap, minute: 60))
        XCTAssertFalse(QuietWindow.contains(wrap, minute: 200))
        XCTAssertTrue(QuietWindow.contains(wrap, minute: 10080 + 60))
        XCTAssertFalse(QuietWindow.contains(WeekWindow(startMinute: 5, endMinute: 5), minute: 5))
        XCTAssertTrue(QuietWindow.blocked(minute: 400, windows: [wrap, svc]))
        XCTAssertFalse(QuietWindow.blocked(minute: 5000, windows: [wrap, svc]))
    }
}
