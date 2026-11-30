import XCTest
@testable import LightEngine

final class BeatQuantizeTests: XCTestCase {
    func testNextFire() {
        XCTAssertEqual(BeatQuantize.nextFire(now: 10.2, origin: 0, bpm: 120, beats: 1), 10.5, accuracy: 1e-9)
        XCTAssertEqual(BeatQuantize.nextFire(now: 10.5, origin: 0, bpm: 120, beats: 1), 10.5, accuracy: 1e-9)
        XCTAssertEqual(BeatQuantize.nextFire(now: 10.2, origin: 0, bpm: 120, beats: 4), 12, accuracy: 1e-9)
        XCTAssertEqual(BeatQuantize.nextFire(now: 0, origin: 0.1, bpm: 120, beats: 1), 0.1, accuracy: 1e-9)
        XCTAssertEqual(BeatQuantize.nextFire(now: 3, origin: 0, bpm: 0, beats: 1), 3)
    }

    func testPhase() {
        XCTAssertEqual(BeatQuantize.phase(now: 10.2, origin: 0, bpm: 120, beats: 1), 0.4, accuracy: 1e-9)
        XCTAssertEqual(BeatQuantize.phase(now: 1, origin: 0, bpm: 90, beats: 4), 0.375, accuracy: 1e-9)
        XCTAssertEqual(BeatQuantize.phase(now: -0.25, origin: 0, bpm: 120, beats: 1), 0.5, accuracy: 1e-9)
        XCTAssertEqual(BeatQuantize.phase(now: 1, origin: 0, bpm: 120, beats: 0), 0)
    }
}
