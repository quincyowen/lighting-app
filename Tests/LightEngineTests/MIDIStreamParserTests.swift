import XCTest
@testable import LightEngine

final class MIDIStreamParserTests: XCTestCase {
    func testRunningStatus() {
        var p = MIDIStreamParser()
        XCTAssertEqual(p.feed([0x90, 60, 100, 62, 0]), [[0x90, 60, 100], [0x90, 62, 0]])
        XCTAssertEqual(p.feed([0xC0, 5, 6]), [[0xC0, 5], [0xC0, 6]])
        XCTAssertEqual(p.feed([5, 0x80]), [[0xC0, 5]])
        XCTAssertEqual(p.feed([1, 2]), [[0x80, 1, 2]])
    }

    func testRealtimeAndSplitFeeds() {
        var p = MIDIStreamParser()
        XCTAssertEqual(p.feed([0xB0, 7]), [])
        XCTAssertEqual(p.feed([64, 0xF8, 8, 9]), [[0xB0, 7, 64], [0xF8], [0xB0, 8, 9]])
        XCTAssertEqual(p.feed([0x90, 0xF8, 60, 1]), [[0xF8], [0x90, 60, 1]])
    }

    func testSysExAndSystemCommon() {
        var p = MIDIStreamParser()
        XCTAssertEqual(p.feed([0x90, 1, 2, 0xF0, 0x7E, 0xFE, 0xF7, 3, 4]), [[0x90, 1, 2], [0xFE]])
        XCTAssertEqual(p.feed([0xF2, 1, 2, 3, 0xF6, 0xF1, 9]), [[0xF2, 1, 2], [0xF6], [0xF1, 9]])
        XCTAssertEqual(p.feed([0xF0, 1, 0x90, 5, 6]), [[0x90, 5, 6]])
    }
}
