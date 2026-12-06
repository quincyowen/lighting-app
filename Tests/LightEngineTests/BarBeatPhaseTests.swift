import XCTest
@testable import LightEngine

final class BarBeatPhaseTests: XCTestCase {
    func testPositions() {
        XCTAssertEqual(BarBeatPhase.at(seconds: 0, bpm: 120, beatsPerBar: 4), BarBeat(bar: 0, beat: 0, fraction: 0))
        XCTAssertEqual(BarBeatPhase.at(seconds: 2.25, bpm: 120, beatsPerBar: 4), BarBeat(bar: 1, beat: 0, fraction: 0.5))
        XCTAssertEqual(BarBeatPhase.at(seconds: 1.5, bpm: 60, beatsPerBar: 3), BarBeat(bar: 0, beat: 1, fraction: 0.5))
        XCTAssertEqual(BarBeatPhase.at(seconds: 7, bpm: 60, beatsPerBar: 3), BarBeat(bar: 2, beat: 1, fraction: 0))
    }

    func testInvalidAndLabel() {
        XCTAssertEqual(BarBeatPhase.at(seconds: 3, bpm: 0, beatsPerBar: 4), BarBeat(bar: 0, beat: 0, fraction: 0))
        XCTAssertEqual(BarBeatPhase.at(seconds: -1, bpm: 120, beatsPerBar: 4), BarBeat(bar: 0, beat: 0, fraction: 0))
        XCTAssertEqual(BarBeatPhase.at(seconds: 3, bpm: 120, beatsPerBar: 0), BarBeat(bar: 0, beat: 0, fraction: 0))
        XCTAssertEqual(BarBeatPhase.label(BarBeat(bar: 1, beat: 2, fraction: 0.3)), "2.3")
    }
}
