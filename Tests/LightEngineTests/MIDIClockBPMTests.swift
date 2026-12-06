import XCTest
@testable import LightEngine

final class MIDIClockBPMTests: XCTestCase {
    func testConversions() {
        XCTAssertEqual(try XCTUnwrap(MIDIClockBPM.bpm(tickInterval: 0.025)), 100, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(MIDIClockBPM.tickInterval(bpm: 120)), 60.0 / 2880.0, accuracy: 1e-12)
        XCTAssertNil(MIDIClockBPM.bpm(tickInterval: 0))
        XCTAssertNil(MIDIClockBPM.tickInterval(bpm: -5))
        XCTAssertEqual(MIDIClockBPM.ticksPerBeat, 24)
    }

    func testAverage() {
        XCTAssertEqual(try XCTUnwrap(MIDIClockBPM.bpm(tickIntervals: [0.02, 0.03, -1])), 100, accuracy: 1e-9)
        XCTAssertNil(MIDIClockBPM.bpm(tickIntervals: []))
        XCTAssertNil(MIDIClockBPM.bpm(tickIntervals: [0, -2]))
    }
}
