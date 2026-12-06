import XCTest
@testable import LightEngine

final class MIDINoteParseTests: XCTestCase {
    func testNames() {
        XCTAssertEqual(MIDINoteParse.parse("C4"), 60)
        XCTAssertEqual(MIDINoteParse.parse("A4"), 69)
        XCTAssertEqual(MIDINoteParse.parse("c#4"), 61)
        XCTAssertEqual(MIDINoteParse.parse("Bb3"), 58)
        XCTAssertEqual(MIDINoteParse.parse("C-1"), 0)
        XCTAssertEqual(MIDINoteParse.parse(" G9 "), 127)
    }

    func testRejects() {
        XCTAssertNil(MIDINoteParse.parse("G#9"))
        XCTAssertNil(MIDINoteParse.parse("H2"))
        XCTAssertNil(MIDINoteParse.parse("C"))
        XCTAssertNil(MIDINoteParse.parse("Cb-1"))
        XCTAssertNil(MIDINoteParse.parse(""))
    }
}
