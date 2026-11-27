import XCTest
@testable import LightEngine

final class TimecodeTests: XCTestCase {
    func testFramesAndParse() {
        XCTAssertEqual(Timecode.frames(hours: 1, minutes: 2, seconds: 3, frames: 4, fps: 30), 111694)
        XCTAssertEqual(Timecode.parse("01:02:03:04", fps: 30), 111694)
        XCTAssertEqual(Timecode.parse("00:00:01:00", fps: 25), 25)
    }

    func testParseRejects() {
        XCTAssertNil(Timecode.parse("00:61:00:00", fps: 30))
        XCTAssertNil(Timecode.parse("00:00:00:30", fps: 30))
        XCTAssertNil(Timecode.parse("1:2:3", fps: 30))
        XCTAssertNil(Timecode.parse("aa:00:00:00", fps: 30))
        XCTAssertNil(Timecode.parse("00:00:00:00", fps: 0))
    }

    func testFormat() {
        XCTAssertEqual(Timecode.format(111694, fps: 30), "01:02:03:04")
        XCTAssertEqual(Timecode.format(25, fps: 25), "00:00:01:00")
        XCTAssertEqual(Timecode.format(-5, fps: 30), "00:00:00:00")
        XCTAssertEqual(Timecode.format(1080029, fps: 30), "10:00:00:29")
        XCTAssertEqual(Timecode.seconds(45, fps: 30), 1.5)
    }
}
