import XCTest
@testable import LightEngine

final class FrameDiffTests: XCTestCase {
    func testChanged() {
        XCTAssertEqual(FrameDiff.changed(old: [1, 2, 3], new: [1, 5, 3, 0, 9]), [1, 4])
        XCTAssertEqual(FrameDiff.changed(old: [7, 7], new: []), [0, 1])
        XCTAssertEqual(FrameDiff.changed(old: [], new: []), [])
    }

    func testRanges() {
        XCTAssertEqual(FrameDiff.ranges([1, 2, 3, 7, 9, 10]), [[1, 3], [7, 1], [9, 2]])
        XCTAssertEqual(FrameDiff.ranges([]), [])
    }
}
