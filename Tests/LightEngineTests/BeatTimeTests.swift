import XCTest
@testable import LightEngine

final class BeatTimeTests: XCTestCase {
    func testConversions() {
        XCTAssertEqual(BeatTime.seconds(bpm: 120, beats: 4), 2, accuracy: 0.0001)
        XCTAssertEqual(BeatTime.seconds(bpm: 60, beats: 1.5), 1.5, accuracy: 0.0001)
        XCTAssertEqual(BeatTime.seconds(bpm: 0, beats: 4), 0)
        XCTAssertEqual(BeatTime.beats(bpm: 90, seconds: 2), 3, accuracy: 0.0001)
        XCTAssertEqual(BeatTime.beats(bpm: -5, seconds: 2), 0)
    }

    func testSnappedFade() {
        XCTAssertEqual(BeatTime.snappedFade(bpm: 120, seconds: 1.1), 1.0, accuracy: 0.0001)
        XCTAssertEqual(BeatTime.snappedFade(bpm: 120, seconds: 0.1), 0.25, accuracy: 0.0001)
        XCTAssertEqual(BeatTime.snappedFade(bpm: 120, seconds: 1.4), 1.5, accuracy: 0.0001)
        XCTAssertEqual(BeatTime.snappedFade(bpm: 60, seconds: 2.74), 2.5, accuracy: 0.0001)
    }

    func testNoTempoLeavesTheFadeAlone() {
        XCTAssertEqual(BeatTime.snappedFade(bpm: 0, seconds: 3), 3)
        XCTAssertEqual(BeatTime.snappedFade(bpm: -10, seconds: 0.2), 0.2)
    }
}
