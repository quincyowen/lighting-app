import XCTest
@testable import LightEngine

final class MIDITriggerLabelTests: XCTestCase {
    func testNoteName() {
        XCTAssertEqual(MIDITriggerLabel.noteName(60), "C4")
        XCTAssertEqual(MIDITriggerLabel.noteName(0), "C-1")
        XCTAssertEqual(MIDITriggerLabel.noteName(61), "C#4")
        XCTAssertEqual(MIDITriggerLabel.noteName(128), "?")
    }

    func testLabels() {
        XCTAssertEqual(MIDITriggerLabel.label(channel: 1, kind: "note", number: 60), "Ch 1 \u{00B7} Note 60 (C4)")
        XCTAssertEqual(MIDITriggerLabel.label(channel: 10, kind: "CC", number: 7), "Ch 10 \u{00B7} CC 7")
        XCTAssertEqual(MIDITriggerLabel.label(channel: 0, kind: "program", number: 3), "Ch ? \u{00B7} PC 3")
        XCTAssertEqual(MIDITriggerLabel.label(channel: 2, kind: "pitch", number: 1), "Ch 2 \u{00B7} pitch 1")
    }
}
