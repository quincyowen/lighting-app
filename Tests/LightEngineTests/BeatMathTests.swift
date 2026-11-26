import XCTest
@testable import LightEngine

final class BeatMathTests: XCTestCase {
    func testMultiplierAndSeconds() {
        XCTAssertEqual(BeatMath.clampMultiplier(24), 12, accuracy: 1e-9)
        XCTAssertEqual(BeatMath.clampMultiplier(0), 1.0 / 12.0, accuracy: 1e-9)
        XCTAssertEqual(BeatMath.beatSeconds(bpm: 120, multiplier: 1), 0.5, accuracy: 1e-9)
        XCTAssertEqual(BeatMath.beatSeconds(bpm: 120, multiplier: 2), 0.25, accuracy: 1e-9)
        XCTAssertEqual(BeatMath.beatSeconds(bpm: 120, multiplier: 0.5), 1.0, accuracy: 1e-9)
        XCTAssertEqual(BeatMath.beatSeconds(bpm: 120, multiplier: 24), 0.5 / 12, accuracy: 1e-9)
        XCTAssertEqual(BeatMath.beatSeconds(bpm: 0, multiplier: 1), 60, accuracy: 1e-9)
        XCTAssertEqual(BeatMath.stepSeconds(lengthBeats: 2, bpm: 120, multiplier: 1), 1.0, accuracy: 1e-9)
        XCTAssertEqual(BeatMath.stepSeconds(lengthBeats: -1, bpm: 120, multiplier: 1), 0, accuracy: 1e-9)
    }

    func testQuantizedStart() {
        func q(_ now: Double, origin: Double = 0, multiplier: Double = 1, quantum: Int = 1, offset: Double = 0) -> Double {
            BeatMath.nextQuantizedStart(now: now, origin: origin, bpm: 120, multiplier: multiplier, quantum: quantum, offsetBeats: offset)
        }
        XCTAssertEqual(q(0), 0, accuracy: 1e-9)
        XCTAssertEqual(q(0.1), 0.5, accuracy: 1e-9)
        XCTAssertEqual(q(0.5), 0.5, accuracy: 1e-9)
        XCTAssertEqual(q(0.1, quantum: 4), 2.0, accuracy: 1e-9)
        XCTAssertEqual(q(2.1, quantum: 4), 4.0, accuracy: 1e-9)
        XCTAssertEqual(q(0.1, quantum: 4, offset: 1), 0.5, accuracy: 1e-9)
        XCTAssertEqual(q(0.6, quantum: 4, offset: 1), 2.5, accuracy: 1e-9)
        XCTAssertEqual(q(3, origin: 10), 3.0, accuracy: 1e-9)
        XCTAssertEqual(q(0.1, multiplier: 2), 0.25, accuracy: 1e-9)
    }
}