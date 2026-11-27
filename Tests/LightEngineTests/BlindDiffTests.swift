import XCTest
@testable import LightEngine

final class BlindDiffTests: XCTestCase {
    func testChanges() {
        let live: [String: [String: Double]] = ["a": ["dimmer": 1, "pan": 0.5], "b": ["dimmer": 0.2]]
        let blind: [String: [String: Double]] = ["a": ["dimmer": 1, "pan": 0.6], "c": ["red": 1], "b": ["dimmer": 0.2005]]
        XCTAssertEqual(BlindDiff.changes(live: live, blind: blind, tolerance: 0.001), ["a.pan", "c.red"])
        XCTAssertEqual(BlindDiff.changes(live: live, blind: [:], tolerance: 0.001), ["a.dimmer", "a.pan", "b.dimmer"])
        XCTAssertEqual(BlindDiff.changes(live: [:], blind: [:], tolerance: 0), [])
        XCTAssertEqual(BlindDiff.changes(live: ["a": ["dimmer": 0]], blind: [:], tolerance: 0), [])
    }
}
