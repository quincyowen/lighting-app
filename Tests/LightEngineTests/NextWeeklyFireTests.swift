import XCTest
@testable import LightEngine

final class NextWeeklyFireTests: XCTestCase {
    func testNext() {
        XCTAssertEqual(NextWeeklyFire.minuteOfWeek(weekday: 0, hour: 9, minute: 30), 570)
        XCTAssertNil(NextWeeklyFire.minuteOfWeek(weekday: 7, hour: 9, minute: 30))
        XCTAssertEqual(NextWeeklyFire.minutesUntilNext(now: 540, weekdays: [0], hour: 9, minute: 30, includeNow: false), 30)
        XCTAssertEqual(NextWeeklyFire.minutesUntilNext(now: 540, weekdays: [6], hour: 23, minute: 0, includeNow: false), 9480)
        XCTAssertEqual(NextWeeklyFire.minutesUntilNext(now: 540, weekdays: [0], hour: 9, minute: 0, includeNow: true), 0)
        XCTAssertEqual(NextWeeklyFire.minutesUntilNext(now: 540, weekdays: [0], hour: 9, minute: 0, includeNow: false), 10080)
        XCTAssertEqual(NextWeeklyFire.minutesUntilNext(now: 3480, weekdays: [1, 3, 9], hour: 8, minute: 0, includeNow: false), 1320)
        XCTAssertNil(NextWeeklyFire.minutesUntilNext(now: 540, weekdays: [8], hour: 9, minute: 0, includeNow: false))
        XCTAssertNil(NextWeeklyFire.minutesUntilNext(now: 20000, weekdays: [0], hour: 9, minute: 0, includeNow: false))
    }

    func testText() {
        XCTAssertEqual(NextWeeklyFire.text(minutes: 30), "in 30m")
        XCTAssertEqual(NextWeeklyFire.text(minutes: 125), "in 2h 5m")
        XCTAssertEqual(NextWeeklyFire.text(minutes: 9480), "in 6d 14h")
        XCTAssertEqual(NextWeeklyFire.text(minutes: 0), "now")
    }
}
