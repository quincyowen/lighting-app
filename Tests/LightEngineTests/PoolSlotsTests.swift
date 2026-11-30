import XCTest
@testable import LightEngine

final class PoolSlotsTests: XCTestCase {
    let used: Set<Int> = [1, 2, 4, 7, 8]

    func testFree() {
        XCTAssertEqual(PoolSlots.nextFree(used), 3)
        XCTAssertEqual(PoolSlots.nextFree(used, start: 4), 5)
        XCTAssertEqual(PoolSlots.nextFree(used, start: -3), 3)
        XCTAssertEqual(PoolSlots.freeRun(used, count: 3), [3, 5, 6])
        XCTAssertEqual(PoolSlots.freeRun(used, count: 0), [])
    }

    func testBlockAndCompact() {
        XCTAssertEqual(PoolSlots.block(used, count: 2), 5)
        XCTAssertEqual(PoolSlots.block(used, count: 3), 9)
        XCTAssertEqual(PoolSlots.block(used, count: 1), 3)
        XCTAssertEqual(PoolSlots.block(used, count: 0, start: 4), 4)
        XCTAssertEqual(PoolSlots.compacted([2, 5, 9]), [2: 1, 5: 2, 9: 3])
        XCTAssertEqual(PoolSlots.compacted([]), [:])
    }
}
