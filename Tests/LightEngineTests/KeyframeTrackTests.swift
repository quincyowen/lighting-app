import XCTest
@testable import LightEngine

final class KeyframeTrackTests: XCTestCase {
    private let keys = [
        Keyframe(time: 4, value: 0.2, mode: "step"),
        Keyframe(time: 0, value: 0, mode: "linear"),
        Keyframe(time: 2, value: 1, mode: "smooth"),
        Keyframe(time: 6, value: 1, mode: "linear"),
    ]

    func testModes() {
        XCTAssertEqual(KeyframeTrack.value(keys, at: 1)!, 0.5, accuracy: 1e-9)
        XCTAssertEqual(KeyframeTrack.value(keys, at: 2.5)!, 1 - 0.8 * 0.15625, accuracy: 1e-9)
        XCTAssertEqual(KeyframeTrack.value(keys, at: 3)!, 0.6, accuracy: 1e-9)
        XCTAssertEqual(KeyframeTrack.value(keys, at: 5)!, 0.2, accuracy: 1e-9)
    }

    func testEnds() {
        XCTAssertEqual(KeyframeTrack.value(keys, at: -1), 0)
        XCTAssertEqual(KeyframeTrack.value(keys, at: 9), 1)
        XCTAssertNil(KeyframeTrack.value([], at: 1))
        XCTAssertEqual(KeyframeTrack.value([Keyframe(time: 1, value: 7, mode: "x")], at: 3), 7)
    }
}
