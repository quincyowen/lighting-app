import XCTest
@testable import LightEngine

final class MIDIChannelTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(MIDIChannelText.text(0), "Omni")
        XCTAssertEqual(MIDIChannelText.text(1), "Ch 1")
        XCTAssertEqual(MIDIChannelText.text(16), "Ch 16")
        XCTAssertEqual(MIDIChannelText.text(17), "Invalid")
        XCTAssertEqual(MIDIChannelText.text(-1), "Invalid")
    }

    func testParse() {
        XCTAssertEqual(MIDIChannelText.parse("Ch 5"), 5)
        XCTAssertEqual(MIDIChannelText.parse("ch10"), 10)
        XCTAssertEqual(MIDIChannelText.parse(" OMNI "), 0)
        XCTAssertEqual(MIDIChannelText.parse("3"), 3)
        XCTAssertNil(MIDIChannelText.parse("17"))
        XCTAssertNil(MIDIChannelText.parse("0"))
        XCTAssertNil(MIDIChannelText.parse("ch"))
    }
}
