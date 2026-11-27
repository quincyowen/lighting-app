import XCTest
@testable import LightEngine

final class FrameActionsTests: XCTestCase {
    let frameOf = ["c1": "Walk-in", "c2": "Walk-in", "c3": "Worship", "c4": "Worship"]

    func testActiveIn() {
        XCTAssertEqual(FrameActions.activeIn(frame: "Walk-in", frameOf: frameOf, active: ["c2", "c1", "c3"]), ["c1", "c2"])
        XCTAssertEqual(FrameActions.activeIn(frame: "Sermon", frameOf: frameOf, active: ["c1"]), [])
    }

    func testDeactivateAll() {
        XCTAssertEqual(FrameActions.deactivateAll(inFrame: "Walk-in", frameOf: frameOf, active: ["c1", "c3", "x"]), ["c3", "x"])
        XCTAssertEqual(FrameActions.deactivateAll(inFrame: "Worship", frameOf: frameOf, active: []), [])
    }
}
