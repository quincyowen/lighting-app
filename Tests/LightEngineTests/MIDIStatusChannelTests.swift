import XCTest
@testable import LightEngine

final class MIDIStatusChannelTests: XCTestCase {
    func testChannels() {
        XCTAssertEqual(MIDIStatusChannel.channel(0x90), 1)
        XCTAssertEqual(MIDIStatusChannel.channel(0x9F), 16)
        XCTAssertEqual(MIDIStatusChannel.channel(0xB3), 4)
        XCTAssertEqual(MIDIStatusChannel.channel(0xEF), 16)
    }

    func testNotChannelVoice() {
        XCTAssertNil(MIDIStatusChannel.channel(0x7F))
        XCTAssertNil(MIDIStatusChannel.channel(0xF0))
        XCTAssertNil(MIDIStatusChannel.channel(0xF8))
    }
}
