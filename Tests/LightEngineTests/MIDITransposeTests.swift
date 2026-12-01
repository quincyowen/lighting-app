import XCTest
@testable import LightEngine

final class MIDITransposeTests: XCTestCase {
    func testTranspose() {
        XCTAssertEqual(MIDITranspose.transpose(60, semitones: 12), 72)
        XCTAssertEqual(MIDITranspose.transpose(60, semitones: -60), 0)
        XCTAssertNil(MIDITranspose.transpose(120, semitones: 12))
        XCTAssertNil(MIDITranspose.transpose(5, semitones: -6))
        XCTAssertNil(MIDITranspose.transpose(200, semitones: 0))
    }

    func testOctave() {
        XCTAssertEqual(MIDITranspose.octave(60), 4)
        XCTAssertEqual(MIDITranspose.octave(59), 3)
        XCTAssertEqual(MIDITranspose.octave(0), -1)
        XCTAssertEqual(MIDITranspose.octave(127), 9)
        XCTAssertNil(MIDITranspose.octave(128))
        XCTAssertEqual(MIDITranspose.toOctave(61, 2), 37)
        XCTAssertEqual(MIDITranspose.toOctave(67, 9), 127)
        XCTAssertNil(MIDITranspose.toOctave(68, 9))
        XCTAssertEqual(MIDITranspose.toOctave(0, -1), 0)
        XCTAssertNil(MIDITranspose.toOctave(5, -2))
        XCTAssertNil(MIDITranspose.toOctave(-1, 4))
    }
}
