import XCTest
@testable import LightEngine

final class MSCEncoderTests: XCTestCase {
    func testMessages() {
        XCTAssertEqual(MSCEncoder.message(device: 1, command: "GO", cue: "1.5", list: "2"), [0xF0, 0x7F, 0x01, 0x02, 0x01, 0x01, 0x31, 0x2E, 0x35, 0x00, 0x32, 0xF7])
        XCTAssertEqual(MSCEncoder.message(device: 127, command: " stop ", cue: nil, list: nil), [0xF0, 0x7F, 0x7F, 0x02, 0x01, 0x02, 0xF7])
        XCTAssertEqual(MSCEncoder.message(device: 0, command: "go_off", cue: "", list: " "), [0xF0, 0x7F, 0x00, 0x02, 0x01, 0x0B, 0xF7])
        XCTAssertEqual(MSCEncoder.message(device: 3, command: "reset", cue: "10", list: nil), [0xF0, 0x7F, 0x03, 0x02, 0x01, 0x0A, 0x31, 0x30, 0xF7])
    }

    func testInvalid() {
        XCTAssertNil(MSCEncoder.message(device: 1, command: "go", cue: "1a", list: nil))
        XCTAssertNil(MSCEncoder.message(device: 128, command: "go", cue: nil, list: nil))
        XCTAssertNil(MSCEncoder.message(device: 1, command: "go", cue: nil, list: "2"))
        XCTAssertNil(MSCEncoder.message(device: 1, command: "jump", cue: "1", list: nil))
        XCTAssertNil(MSCEncoder.message(device: 1, command: "go", cue: "1", list: "x"))
    }
}
