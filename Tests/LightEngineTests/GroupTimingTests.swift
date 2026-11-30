import XCTest
@testable import LightEngine

final class GroupTimingTests: XCTestCase {
    private let timings: [String: [Double]] = ["dimmer": [0, 2], "color": [1, 4], "position": [3], "gobo": [-1, -2]]

    func testProgress() {
        XCTAssertEqual(GroupTiming.progress(group: "dimmer", timings: timings, elapsed: 1), 0.5, accuracy: 1e-9)
        XCTAssertEqual(GroupTiming.progress(group: "color", timings: timings, elapsed: 0.5), 0)
        XCTAssertEqual(GroupTiming.progress(group: "color", timings: timings, elapsed: 2), 0.25, accuracy: 1e-9)
        XCTAssertEqual(GroupTiming.progress(group: "position", timings: timings, elapsed: 2.9), 0)
        XCTAssertEqual(GroupTiming.progress(group: "position", timings: timings, elapsed: 3), 1)
        XCTAssertEqual(GroupTiming.progress(group: "gobo", timings: timings, elapsed: 0), 1)
        XCTAssertEqual(GroupTiming.progress(group: "beam", timings: timings, elapsed: 0), 1)
    }

    func testDuration() {
        XCTAssertEqual(GroupTiming.duration(timings), 5)
        XCTAssertFalse(GroupTiming.isDone(timings, elapsed: 4.9))
        XCTAssertTrue(GroupTiming.isDone(timings, elapsed: 5))
        XCTAssertEqual(GroupTiming.duration([:]), 0)
    }
}
