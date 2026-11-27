import XCTest
@testable import LightEngine

final class MSCParserTests: XCTestCase {
    func testGoWithCue() {
        XCTAssertEqual(MSCParser.parse([0xF0, 0x7F, 0x01, 0x02, 0x01, 0x01, 0x31, 0x2E, 0x35, 0xF7]),
                       MSCMessage(deviceID: 1, format: 1, command: .go, cue: "1.5", list: nil))
    }

    func testGoWithCueAndList() {
        XCTAssertEqual(MSCParser.parse([0xF0, 0x7F, 0x7F, 0x02, 0x01, 0x01, 0x31, 0x32, 0x00, 0x33, 0xF7]),
                       MSCMessage(deviceID: 0x7F, format: 1, command: .go, cue: "12", list: "3"))
        XCTAssertEqual(MSCParser.parse([0xF0, 0x7F, 0x01, 0x02, 0x01, 0x01, 0x31, 0x2E, 0x35, 0x00, 0xF7]),
                       MSCMessage(deviceID: 1, format: 1, command: .go, cue: "1.5", list: nil))
    }

    func testNoCueAndStop() {
        XCTAssertEqual(MSCParser.parse([0xF0, 0x7F, 0x01, 0x02, 0x01, 0x01, 0xF7]),
                       MSCMessage(deviceID: 1, format: 1, command: .go, cue: nil, list: nil))
        XCTAssertEqual(MSCParser.parse([0xF0, 0x7F, 0x01, 0x02, 0x01, 0x02, 0x35, 0xF7]),
                       MSCMessage(deviceID: 1, format: 1, command: .stop, cue: "5", list: nil))
    }

    func testInvalid() {
        XCTAssertNil(MSCParser.parse([0xF0, 0x7F, 0x01, 0x02, 0x01, 0x55, 0xF7]))
        XCTAssertNil(MSCParser.parse([0xF0, 0x7F, 0x01, 0x02, 0x01, 0x01, 0x31]))
        XCTAssertNil(MSCParser.parse([0xF0, 0xF7]))
        XCTAssertNil(MSCParser.parse([0xF0, 0x7F, 0x01, 0x01, 0x01, 0x01, 0xF7]))
    }

    func testMatches() {
        let m = MSCMessage(deviceID: 1, format: 1, command: .go, cue: nil, list: nil)
        XCTAssertTrue(MSCParser.matches(m, myDeviceID: 1))
        XCTAssertFalse(MSCParser.matches(m, myDeviceID: 2))
        let all = MSCMessage(deviceID: 0x7F, format: 1, command: .go, cue: nil, list: nil)
        XCTAssertTrue(MSCParser.matches(all, myDeviceID: 3))
    }
}
