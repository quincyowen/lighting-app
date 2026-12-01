import XCTest
@testable import LightEngine

final class MIDIStatusNameTests: XCTestCase {
    func testName() {
        XCTAssertEqual(MIDIStatusName.name(0x90), "Note On ch 1")
        XCTAssertEqual(MIDIStatusName.name(0x8F), "Note Off ch 16")
        XCTAssertEqual(MIDIStatusName.name(0xB3), "Control Change ch 4")
        XCTAssertEqual(MIDIStatusName.name(0xE0), "Pitch Bend ch 1")
        XCTAssertEqual(MIDIStatusName.name(0xD5), "Channel Pressure ch 6")
        XCTAssertEqual(MIDIStatusName.name(0xF8), "Clock")
        XCTAssertEqual(MIDIStatusName.name(0xF0), "SysEx")
        XCTAssertEqual(MIDIStatusName.name(0xF2), "System")
        XCTAssertEqual(MIDIStatusName.name(0x40), "Data")
        XCTAssertEqual(MIDIStatusName.name(300), "Invalid")
    }
}
