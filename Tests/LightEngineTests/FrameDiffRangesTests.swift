import XCTest
@testable import LightEngine

final class FrameDiffRangesTests: XCTestCase {
    func testRuns() {
        let o: [UInt8] = [0, 0, 0, 0, 0, 0], n: [UInt8] = [9, 9, 0, 0, 5, 0]
        XCTAssertEqual(FrameDiffRanges.runs(old: o, new: n, mergeGap: 0), [ChannelRun(start: 1, count: 2), ChannelRun(start: 5, count: 1)])
        XCTAssertEqual(FrameDiffRanges.runs(old: o, new: n, mergeGap: 2), [ChannelRun(start: 1, count: 5)])
        XCTAssertEqual(FrameDiffRanges.runs(old: o, new: n, mergeGap: 1), [ChannelRun(start: 1, count: 2), ChannelRun(start: 5, count: 1)])
        XCTAssertEqual(FrameDiffRanges.runs(old: [1, 2], new: [1, 2, 0, 7], mergeGap: 0), [ChannelRun(start: 4, count: 1)])
        XCTAssertEqual(FrameDiffRanges.runs(old: [3], new: [], mergeGap: 0), [ChannelRun(start: 1, count: 1)])
        XCTAssertEqual(FrameDiffRanges.runs(old: [4, 4], new: [4, 4], mergeGap: 3), [])
    }

    func testText() {
        XCTAssertEqual(FrameDiffRanges.text([ChannelRun(start: 1, count: 2), ChannelRun(start: 5, count: 1)]), "1-2, 5")
        XCTAssertEqual(FrameDiffRanges.text([]), "no changes")
    }
}
