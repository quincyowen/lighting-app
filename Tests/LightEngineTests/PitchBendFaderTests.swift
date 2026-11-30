import XCTest
@testable import LightEngine

final class PitchBendFaderTests: XCTestCase {
    func testEncode() {
        XCTAssertEqual(PitchBendFader.encode(level: 1, fader: 0), [0xE0, 0x7F, 0x7F])
        XCTAssertEqual(PitchBendFader.encode(level: 0.5, fader: 8), [0xE8, 0x00, 0x40])
        XCTAssertEqual(PitchBendFader.encode(level: -1, fader: 2), [0xE2, 0, 0])
        XCTAssertNil(PitchBendFader.encode(level: 0.5, fader: 9))
    }

    func testDecode() {
        let d = PitchBendFader.decode([0xE3, 0x00, 0x40])!
        XCTAssertEqual(d[0], 3)
        XCTAssertEqual(d[1], 8192.0 / 16383, accuracy: 1e-12)
        XCTAssertEqual(PitchBendFader.decode([0xE0, 0x7F, 0x7F]), [0, 1])
        XCTAssertNil(PitchBendFader.decode([0xE9, 0, 0]))
        XCTAssertNil(PitchBendFader.decode([0x90, 0, 0]))
        XCTAssertNil(PitchBendFader.decode([0xE0, 0x80, 0]))
        XCTAssertNil(PitchBendFader.decode([0xE0, 0]))
    }

    func testTouch() {
        XCTAssertEqual(PitchBendFader.touch(note: 104), 0)
        XCTAssertEqual(PitchBendFader.touch(note: 112), 8)
        XCTAssertNil(PitchBendFader.touch(note: 113))
        XCTAssertNil(PitchBendFader.touch(note: 103))
    }
}
