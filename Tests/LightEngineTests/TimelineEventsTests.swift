import XCTest
@testable import LightEngine

final class TimelineEventsTests: XCTestCase {
    let events = [
        TimelineEvent(time: 5, cueID: "a", on: true),
        TimelineEvent(time: 2, cueID: "b", on: true),
        TimelineEvent(time: 5, cueID: "c", on: true),
        TimelineEvent(time: 8, cueID: "a", on: false),
    ]

    func testDue() {
        XCTAssertEqual(TimelineEvents.due(events, previous: 1, now: 5).map(\.cueID), ["b", "a", "c"])
        XCTAssertEqual(TimelineEvents.due(events, previous: 5, now: 8), [TimelineEvent(time: 8, cueID: "a", on: false)])
        XCTAssertEqual(TimelineEvents.due(events, previous: 8, now: 3), [])
        XCTAssertEqual(TimelineEvents.due(events, previous: 2, now: 2), [])
    }

    func testState() {
        XCTAssertEqual(TimelineEvents.state(events, at: 6), ["a": true, "b": true, "c": true])
        XCTAssertEqual(TimelineEvents.state(events, at: 9), ["a": false, "b": true, "c": true])
        XCTAssertEqual(TimelineEvents.state(events, at: 0), [:])
    }
}
