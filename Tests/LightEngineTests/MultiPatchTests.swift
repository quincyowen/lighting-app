import XCTest
@testable import LightEngine

final class MultiPatchTests: XCTestCase {
    func testConflicts() {
        XCTAssertEqual(MultiPatch.conflicts(primary: 1, footprint: 4, extras: [5, 3, 0, 510, 7, 9, 5]), [3, 0, 510, 7, 5])
        XCTAssertEqual(MultiPatch.conflicts(primary: 1, footprint: 4, extras: [509]), [])
        XCTAssertEqual(MultiPatch.conflicts(primary: 1, footprint: 0, extras: [1]), [])
    }

    func testApply() {
        var buf: [UInt8] = [10, 20, 30, 0, 0, 0, 0, 0, 0, 0]
        MultiPatch.apply(&buf, primary: 1, footprint: 3, extras: [5, 2, 8, 9])
        XCTAssertEqual(buf, [10, 20, 30, 0, 10, 20, 30, 10, 20, 30])
        var small: [UInt8] = [1, 2]
        MultiPatch.apply(&small, primary: 2, footprint: 2, extras: [1])
        XCTAssertEqual(small, [1, 2])
    }
}
