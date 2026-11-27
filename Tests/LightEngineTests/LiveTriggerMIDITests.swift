import XCTest
@testable import LightEngine

final class LiveTriggerMIDITests: XCTestCase {
    func testNotes() {
        XCTAssertEqual(LiveTriggerMIDI.decode([0x9F, 10, 100]), .cueOn(10))
        XCTAssertEqual(LiveTriggerMIDI.decode([0x9F, 10, 0]), .cueOff(10))
        XCTAssertEqual(LiveTriggerMIDI.decode([0x8F, 3, 64]), .cueOff(3))
        XCTAssertNil(LiveTriggerMIDI.decode([0x90, 10, 100]))
        XCTAssertNil(LiveTriggerMIDI.decode([0x9F, 10]))
        XCTAssertNil(LiveTriggerMIDI.decode([]))
    }

    func testPagesAndTransport() {
        XCTAssertEqual(LiveTriggerMIDI.decode([0xCF, 0]), .page(0))
        XCTAssertEqual(LiveTriggerMIDI.decode([0xCF, 10]), .page(10))
        XCTAssertNil(LiveTriggerMIDI.decode([0xCF, 11]))
        XCTAssertEqual(LiveTriggerMIDI.decode([0xBF, 1, 3]), .transport(3))
        XCTAssertNil(LiveTriggerMIDI.decode([0xBF, 1, 6]))
        XCTAssertNil(LiveTriggerMIDI.decode([0xBF, 2, 3]))
    }

    func testCueIndex() {
        XCTAssertEqual(LiveTriggerMIDI.cueIndex(page: 1, note: 0), 0)
        XCTAssertEqual(LiveTriggerMIDI.cueIndex(page: 2, note: 5), 133)
    }
}
