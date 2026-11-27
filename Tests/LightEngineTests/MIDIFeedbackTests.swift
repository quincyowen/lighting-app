import XCTest
@testable import LightEngine

final class MIDIFeedbackTests: XCTestCase {
    func testNote() {
        XCTAssertEqual(MIDIFeedback.note(channel: 16, note: 60, on: true), [0x9F, 60, 127])
        XCTAssertEqual(MIDIFeedback.note(channel: 1, note: 200, on: false), [0x90, 72, 0])
        XCTAssertEqual(MIDIFeedback.note(channel: 0, note: 5, on: true, velocity: 0), [0x90, 5, 1])
    }

    func testCC() {
        XCTAssertEqual(MIDIFeedback.cc(channel: 2, controller: 7, value: 0.5), [0xB1, 7, 64])
        XCTAssertEqual(MIDIFeedback.cc(channel: 1, controller: 7, value: 1.4), [0xB0, 7, 127])
        XCTAssertEqual(MIDIFeedback.cc(channel: 1, controller: 7, value: -1), [0xB0, 7, 0])
    }

    func testCC14() {
        XCTAssertEqual(MIDIFeedback.cc14(channel: 1, controller: 1, value: 1), [0xB0, 1, 127, 0xB0, 33, 127])
        XCTAssertEqual(MIDIFeedback.cc14(channel: 1, controller: 1, value: 0.5), [0xB0, 1, 64, 0xB0, 33, 0])
        XCTAssertEqual(MIDIFeedback.cc14(channel: 3, controller: 7, value: 0), [0xB2, 7, 0, 0xB2, 39, 0])
    }
}
