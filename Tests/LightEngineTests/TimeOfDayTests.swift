import XCTest
@testable import LightEngine

final class TimeOfDayTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(TimeOfDay.parse("7:30 PM"), 1170)
        XCTAssertEqual(TimeOfDay.parse("7pm"), 1140)
        XCTAssertEqual(TimeOfDay.parse("12:05 am"), 5)
        XCTAssertEqual(TimeOfDay.parse("12 PM"), 720)
        XCTAssertEqual(TimeOfDay.parse(" 19:30 "), 1170)
        XCTAssertEqual(TimeOfDay.parse("0:00"), 0)
        XCTAssertEqual(TimeOfDay.parse("Noon"), 720)
        XCTAssertNil(TimeOfDay.parse("19"))
        XCTAssertNil(TimeOfDay.parse("13 pm"))
        XCTAssertNil(TimeOfDay.parse("24:00"))
        XCTAssertNil(TimeOfDay.parse("9:5"))
        XCTAssertNil(TimeOfDay.parse("9:60"))
    }

    func testFormat() {
        XCTAssertEqual(TimeOfDay.format(1170, twelveHour: true), "7:30 PM")
        XCTAssertEqual(TimeOfDay.format(5, twelveHour: true), "12:05 AM")
        XCTAssertEqual(TimeOfDay.format(720, twelveHour: true), "12:00 PM")
        XCTAssertEqual(TimeOfDay.format(545, twelveHour: false), "09:05")
        XCTAssertEqual(TimeOfDay.format(-60, twelveHour: false), "23:00")
    }
}
