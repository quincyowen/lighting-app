import XCTest
@testable import LightEngine

final class SetlistClockTests: XCTestCase {
    private let plan = [SetItem(name: "Walk-in", duration: 300), SetItem(name: "Marker", duration: -5), SetItem(name: "Song 1", duration: 240), SetItem(name: "Message", duration: 1800)]

    func testStarts() {
        XCTAssertEqual(SetlistClock.starts(plan), [0, 300, 300, 540])
        XCTAssertEqual(SetlistClock.starts([]), [])
    }

    func testCurrentAndRemaining() {
        XCTAssertEqual(SetlistClock.current(plan, elapsed: 0), 0)
        XCTAssertEqual(SetlistClock.current(plan, elapsed: 300), 2)
        XCTAssertEqual(SetlistClock.current(plan, elapsed: 600), 3)
        XCTAssertNil(SetlistClock.current(plan, elapsed: 2340))
        XCTAssertNil(SetlistClock.current(plan, elapsed: -1))
        XCTAssertEqual(SetlistClock.remaining(plan, elapsed: 400), 140)
        XCTAssertEqual(SetlistClock.remaining(plan, elapsed: 5000), 0)
    }

    func testOvertime() {
        XCTAssertEqual(SetlistClock.overtime(plan, elapsed: 2400), 60)
        XCTAssertEqual(SetlistClock.overtime(plan, elapsed: 100), 0)
    }
}
