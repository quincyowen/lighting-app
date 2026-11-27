import XCTest
@testable import LightEngine

final class FrameStepTests: XCTestCase {
    func testOrder() {
        let ids = ["b", "a", "c", "d", "e"]
        let rects: [[Double]] = [[100, 0, 50, 50], [0, 0, 50, 50], [0, 100, 50, 50], [100, 100, 50, 50], [5]]
        XCTAssertEqual(FrameStep.order(ids: ids, rects: rects), ["a", "b", "c", "d"])
        XCTAssertEqual(FrameStep.order(ids: ["z", "y"], rects: [[0, 0], [0, 0]]), ["y", "z"])
    }

    func testNext() {
        let order = ["a", "b", "c", "d"]
        XCTAssertEqual(FrameStep.next(current: nil, order: order, forward: true), "a")
        XCTAssertEqual(FrameStep.next(current: nil, order: order, forward: false), "d")
        XCTAssertEqual(FrameStep.next(current: "b", order: order, forward: true), "c")
        XCTAssertEqual(FrameStep.next(current: "d", order: order, forward: true), "a")
        XCTAssertEqual(FrameStep.next(current: "a", order: order, forward: false), "d")
        XCTAssertEqual(FrameStep.next(current: "zz", order: order, forward: true), "a")
        XCTAssertNil(FrameStep.next(current: "a", order: [], forward: true))
    }
}
