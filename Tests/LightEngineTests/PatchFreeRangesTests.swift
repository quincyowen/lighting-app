import XCTest
@testable import LightEngine

final class PatchFreeRangesTests: XCTestCase {
    func testFreeRanges() {
        XCTAssertEqual(PatchFreeRanges.free(used: []), [1...512])
        XCTAssertEqual(PatchFreeRanges.free(used: [(1, 10), (20, 5)]), [11...19, 25...512])
        XCTAssertEqual(PatchFreeRanges.free(used: [(5, 10), (8, 10)], size: 20), [1...4, 18...20])
        XCTAssertEqual(PatchFreeRanges.free(used: [(510, 10)]), [1...509])
    }

    func testEdgeCases() {
        XCTAssertEqual(PatchFreeRanges.free(used: [(3, 0)], size: 5), [1...5])
        XCTAssertEqual(PatchFreeRanges.free(used: [(1, 512)]), [])
        XCTAssertEqual(PatchFreeRanges.free(used: [], size: 0), [])
        XCTAssertEqual(PatchFreeRanges.free(used: [(-5, 8)], size: 10), [3...10])
    }

    func testFirstFit() {
        XCTAssertEqual(PatchFreeRanges.firstFit(count: 9, used: [(1, 10), (20, 5)]), 11)
        XCTAssertEqual(PatchFreeRanges.firstFit(count: 10, used: [(1, 10), (20, 5)]), 25)
        XCTAssertNil(PatchFreeRanges.firstFit(count: 600, used: []))
        XCTAssertNil(PatchFreeRanges.firstFit(count: 0, used: []))
    }
}
