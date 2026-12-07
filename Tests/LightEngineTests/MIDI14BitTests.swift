import XCTest
@testable import LightEngine

final class MIDI14BitTests: XCTestCase {
    func testValues() {
        XCTAssertEqual(MIDI14Bit.value(msb: 64, lsb: 0), 8192)
        XCTAssertEqual(MIDI14Bit.value(msb: 127, lsb: 127), 16383)
        XCTAssertEqual(MIDI14Bit.value(msb: 0, lsb: 5), 5)
    }

    func testRejects() {
        XCTAssertNil(MIDI14Bit.value(msb: 128, lsb: 0))
        XCTAssertNil(MIDI14Bit.value(msb: 0, lsb: -1))
    }
}
