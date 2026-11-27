import XCTest
@testable import LightEngine

final class BeatIndicatorTests: XCTestCase {
    func testPosition() {
        XCTAssertEqual(BeatIndicator.position(beats: 0, beatsPerBar: 4), [1, 1])
        XCTAssertEqual(BeatIndicator.position(beats: 3.9, beatsPerBar: 4), [4, 1])
        XCTAssertEqual(BeatIndicator.position(beats: 4, beatsPerBar: 4), [1, 2])
        XCTAssertEqual(BeatIndicator.position(beats: 9.5, beatsPerBar: 4), [2, 3])
        XCTAssertEqual(BeatIndicator.position(beats: -2, beatsPerBar: 4), [1, 1])
        XCTAssertEqual(BeatIndicator.position(beats: 5, beatsPerBar: 0), [1, 6])
    }

    func testDownbeatAndFlash() {
        XCTAssertTrue(BeatIndicator.isDownbeat(beats: 8.2, beatsPerBar: 4))
        XCTAssertFalse(BeatIndicator.isDownbeat(beats: 9, beatsPerBar: 4))
        XCTAssertTrue(BeatIndicator.flash(beats: 2.05, width: 0.1))
        XCTAssertFalse(BeatIndicator.flash(beats: 2.5, width: 0.1))
    }
}
