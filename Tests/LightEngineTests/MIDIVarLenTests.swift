import XCTest
@testable import LightEngine

final class MIDIVarLenTests: XCTestCase {
    func testEncode() {
        XCTAssertEqual(MIDIVarLen.encode(0), [0x00])
        XCTAssertEqual(MIDIVarLen.encode(127), [0x7F])
        XCTAssertEqual(MIDIVarLen.encode(128), [0x81, 0x00])
        XCTAssertEqual(MIDIVarLen.encode(0x2000), [0xC0, 0x00])
        XCTAssertEqual(MIDIVarLen.encode(0x3FFF), [0xFF, 0x7F])
        XCTAssertEqual(MIDIVarLen.encode(0x4000), [0x81, 0x80, 0x00])
        XCTAssertEqual(MIDIVarLen.encode(0x0FFFFFFF), [0xFF, 0xFF, 0xFF, 0x7F])
        XCTAssertEqual(MIDIVarLen.encode(0x10000000), [])
        XCTAssertEqual(MIDIVarLen.encode(-1), [])
    }
}
