import XCTest
@testable import LightEngine

final class NthWeekdayTests: XCTestCase {
    func testWeekday() {
        XCTAssertEqual(NthWeekday.weekday(year: 2026, month: 11, day: 30), 2)
        XCTAssertEqual(NthWeekday.weekday(year: 2026, month: 11, day: 29), 1)
        XCTAssertEqual(NthWeekday.weekday(year: 2000, month: 1, day: 1), 7)
        XCTAssertEqual(NthWeekday.weekday(year: 2024, month: 2, day: 29), 5)
        XCTAssertEqual(NthWeekday.daysInMonth(year: 2024, month: 2), 29)
        XCTAssertEqual(NthWeekday.daysInMonth(year: 2100, month: 2), 28)
        XCTAssertEqual(NthWeekday.daysInMonth(year: 2026, month: 9), 30)
        XCTAssertEqual(NthWeekday.daysInMonth(year: 2026, month: 13), 0)
    }

    func testNth() {
        XCTAssertEqual(NthWeekday.day(n: 2, weekday: 1, year: 2026, month: 5), 10)
        XCTAssertEqual(NthWeekday.day(n: 4, weekday: 5, year: 2026, month: 11), 26)
        XCTAssertEqual(NthWeekday.day(n: -1, weekday: 2, year: 2026, month: 5), 25)
        XCTAssertEqual(NthWeekday.day(n: 1, weekday: 1, year: 2026, month: 11), 1)
        XCTAssertEqual(NthWeekday.day(n: 5, weekday: 1, year: 2026, month: 11), 29)
        XCTAssertNil(NthWeekday.day(n: 5, weekday: 1, year: 2026, month: 2))
        XCTAssertEqual(NthWeekday.day(n: -1, weekday: 7, year: 2026, month: 2), 28)
        XCTAssertNil(NthWeekday.day(n: 0, weekday: 1, year: 2026, month: 5))
        XCTAssertNil(NthWeekday.day(n: 1, weekday: 8, year: 2026, month: 5))
        XCTAssertNil(NthWeekday.day(n: 1, weekday: 1, year: 2026, month: 0))
    }
}
