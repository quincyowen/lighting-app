import XCTest
@testable import LightEngine

final class MIDIValueTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(MIDIValueText.text(64), "64 (50%)")
        XCTAssertEqual(MIDIValueText.text(127), "127 (100%)")
        XCTAssertEqual(MIDIValueText.text(0), "0 (0%)")
        XCTAssertEqual(MIDIValueText.text(200), "127 (100%)")
        XCTAssertEqual(MIDIValueText.text(-5), "0 (0%)")
    }

    func testValue() {
        XCTAssertEqual(MIDIValueText.value(level: 0.5), 64)
        XCTAssertEqual(MIDIValueText.value(level: 1), 127)
        XCTAssertEqual(MIDIValueText.value(level: -1), 0)
    }
}
