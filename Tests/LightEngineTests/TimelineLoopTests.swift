import XCTest
@testable import LightEngine

final class TimelineLoopTests: XCTestCase {
    func testWrap() {
        XCTAssertEqual(TimelineLoop.wrap(5, start: 2, end: 6), 5)
        XCTAssertEqual(TimelineLoop.wrap(7, start: 2, end: 6), 3)
        XCTAssertEqual(TimelineLoop.wrap(10, start: 2, end: 6), 2)
        XCTAssertEqual(TimelineLoop.wrap(1, start: 2, end: 6), 1)
        XCTAssertEqual(TimelineLoop.wrap(9, start: 3, end: 3), 9)
    }

    func testLoops() {
        XCTAssertEqual(TimelineLoop.loopsCompleted(7, start: 2, end: 6), 1)
        XCTAssertEqual(TimelineLoop.loopsCompleted(10, start: 2, end: 6), 2)
        XCTAssertEqual(TimelineLoop.loopsCompleted(1, start: 2, end: 6), 0)
        XCTAssertEqual(TimelineLoop.loopsCompleted(5, start: 4, end: 4), 0)
    }
}
