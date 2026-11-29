import XCTest
@testable import LightEngine

final class TimecodeDropFrameTests: XCTestCase {
    func testToFrames() {
        XCTAssertEqual(TimecodeDropFrame.frameNumber(hours: 0, minutes: 0, seconds: 59, frames: 29), 1799)
        XCTAssertEqual(TimecodeDropFrame.frameNumber(hours: 0, minutes: 1, seconds: 0, frames: 2), 1800)
        XCTAssertEqual(TimecodeDropFrame.frameNumber(hours: 0, minutes: 10, seconds: 0, frames: 0), 17982)
        XCTAssertEqual(TimecodeDropFrame.frameNumber(hours: 1, minutes: 0, seconds: 0, frames: 0), 107892)
        XCTAssertNil(TimecodeDropFrame.frameNumber(hours: 0, minutes: 1, seconds: 0, frames: 0))
        XCTAssertNil(TimecodeDropFrame.frameNumber(hours: 0, minutes: 2, seconds: 0, frames: 1))
        XCTAssertNil(TimecodeDropFrame.frameNumber(hours: 24, minutes: 0, seconds: 0, frames: 0))
    }

    func testToTimecode() {
        XCTAssertEqual(TimecodeDropFrame.format(frameNumber: 1799), "00:00:59;29")
        XCTAssertEqual(TimecodeDropFrame.format(frameNumber: 1800), "00:01:00;02")
        XCTAssertEqual(TimecodeDropFrame.format(frameNumber: 17982), "00:10:00;00")
        XCTAssertEqual(TimecodeDropFrame.format(frameNumber: 107892), "01:00:00;00")
        XCTAssertEqual(TimecodeDropFrame.format(frameNumber: -1), "23:59:59;29")
        for n in [0, 1, 1798, 3597, 17981, 17983, 50000, 2_000_000] {
            let t = TimecodeDropFrame.timecode(frameNumber: n)
            XCTAssertEqual(TimecodeDropFrame.frameNumber(hours: t.hours, minutes: t.minutes, seconds: t.seconds, frames: t.frames), n)
        }
        XCTAssertEqual(TimecodeDropFrame.seconds(frameNumber: 107892), 3599.9964, accuracy: 0.0001)
    }
}
