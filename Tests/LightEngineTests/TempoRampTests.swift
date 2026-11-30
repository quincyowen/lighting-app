import XCTest
@testable import LightEngine

final class TempoRampTests: XCTestCase {
    func testBPM() {
        XCTAssertEqual(TempoRamp.bpm(at: 5, from: 100, to: 140, duration: 10), 120, accuracy: 1e-9)
        XCTAssertEqual(TempoRamp.bpm(at: -1, from: 100, to: 140, duration: 10), 100)
        XCTAssertEqual(TempoRamp.bpm(at: 10, from: 100, to: 140, duration: 10), 140)
        XCTAssertEqual(TempoRamp.bpm(at: 3, from: 100, to: 140, duration: 0), 140)
    }

    func testBeats() {
        XCTAssertEqual(TempoRamp.beats(at: 10, from: 100, to: 140, duration: 10), 20, accuracy: 1e-9)
        XCTAssertEqual(TempoRamp.beats(at: 5, from: 100, to: 140, duration: 10), 550.0 / 60, accuracy: 1e-9)
        XCTAssertEqual(TempoRamp.beats(at: 13, from: 100, to: 140, duration: 10), 27, accuracy: 1e-9)
        XCTAssertEqual(TempoRamp.beats(at: -6, from: 100, to: 140, duration: 10), -10, accuracy: 1e-9)
        XCTAssertEqual(TempoRamp.beats(at: 6, from: 100, to: 120, duration: 0), 12, accuracy: 1e-9)
    }
}
