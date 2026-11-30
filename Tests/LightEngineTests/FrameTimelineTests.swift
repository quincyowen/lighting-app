import XCTest
@testable import LightEngine

final class FrameTimelineTests: XCTestCase {
    private let times: [Double] = [0, 0.5, 1, 2]

    func testIndex() {
        XCTAssertEqual(FrameTimeline.index(times: times, at: 0.7, loop: false), 1)
        XCTAssertEqual(FrameTimeline.index(times: times, at: 5, loop: false), 3)
        XCTAssertEqual(FrameTimeline.index(times: times, at: 1, loop: false), 2)
        XCTAssertNil(FrameTimeline.index(times: [0.5, 1], at: 0.2, loop: false))
        XCTAssertNil(FrameTimeline.index(times: [], at: 1, loop: true))
    }

    func testLoop() {
        XCTAssertEqual(FrameTimeline.index(times: times, at: 2.6, loop: true), 1)
        XCTAssertEqual(FrameTimeline.index(times: times, at: 4, loop: true), 0)
        XCTAssertEqual(FrameTimeline.index(times: times, at: -0.5, loop: true), 2)
        XCTAssertEqual(FrameTimeline.index(times: [0], at: 9, loop: true), 0)
    }

    func testTrim() {
        XCTAssertEqual(FrameTimeline.trimmed(times: times, from: 0.5, to: 1.5), [0, 0.5])
        XCTAssertEqual(FrameTimeline.trimmed(times: times, from: 3, to: 1), [])
    }
}
