import XCTest
@testable import LightEngine

final class MIDINoteNameTests: XCTestCase {
    func testName() {
        XCTAssertEqual(MIDINoteName.name(60, middleCOctave: 3), "C3")
        XCTAssertEqual(MIDINoteName.name(61, middleCOctave: 4), "C#4")
        XCTAssertEqual(MIDINoteName.name(0, middleCOctave: 3), "C-2")
        XCTAssertEqual(MIDINoteName.name(127, middleCOctave: 3), "G8")
        XCTAssertEqual(MIDINoteName.name(128, middleCOctave: 3), "")
    }

    func testNumber() {
        XCTAssertEqual(MIDINoteName.number("C3", middleCOctave: 3), 60)
        XCTAssertEqual(MIDINoteName.number("c#4", middleCOctave: 4), 61)
        XCTAssertEqual(MIDINoteName.number("C-2", middleCOctave: 3), 0)
        XCTAssertNil(MIDINoteName.number("H3", middleCOctave: 3))
        XCTAssertNil(MIDINoteName.number("G9", middleCOctave: 3))
        XCTAssertNil(MIDINoteName.number("C", middleCOctave: 3))
    }
}
