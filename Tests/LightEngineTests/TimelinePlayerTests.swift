import XCTest
@testable import LightEngine

final class TimelinePlayerTests: XCTestCase {
    let events = [
        TimelineEvent(time: 5, cueID: "a", on: true),
        TimelineEvent(time: 2, cueID: "b", on: true),
        TimelineEvent(time: 5, cueID: "c", on: true),
        TimelineEvent(time: 8, cueID: "a", on: false),
    ]

    func testPlayForwardThenJumpAndRewind() {
        var p = TimelinePlayer(events: events, maxJump: 2)
        XCTAssertEqual(p.advance(to: 1), .chase([:]))
        XCTAssertEqual(p.advance(to: 2.5), .fire([TimelineEvent(time: 2, cueID: "b", on: true)]))
        XCTAssertEqual(p.advance(to: 4), .fire([]))
        XCTAssertEqual(p.advance(to: 5), .fire([TimelineEvent(time: 5, cueID: "a", on: true), TimelineEvent(time: 5, cueID: "c", on: true)]))
        XCTAssertEqual(p.advance(to: 9), .chase(["a": false, "b": true, "c": true]))
        XCTAssertEqual(p.advance(to: 3), .chase(["b": true]))
        XCTAssertEqual(p.lastTime, 3)
    }
}
