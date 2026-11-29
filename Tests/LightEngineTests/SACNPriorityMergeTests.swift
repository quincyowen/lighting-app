import XCTest
@testable import LightEngine

final class SACNPriorityMergeTests: XCTestCase {
    func testPacketPriority() {
        let a = SACNPriorityMerge.Source(levels: [10, 200, 30], priority: 100)
        let b = SACNPriorityMerge.Source(levels: [50, 20], priority: 100)
        let c = SACNPriorityMerge.Source(levels: [1, 1, 1], priority: 120)
        XCTAssertEqual(SACNPriorityMerge.merge([a, b], slots: 4), [50, 200, 30, 0])
        XCTAssertEqual(SACNPriorityMerge.merge([a, b, c], slots: 3), [1, 1, 1])
        XCTAssertEqual(SACNPriorityMerge.merge([], slots: 2), [0, 0])
        XCTAssertEqual(SACNPriorityMerge.merge([a]).count, 512)
    }

    func testPerAddressPriority() {
        let desk = SACNPriorityMerge.Source(levels: [100, 100, 100], priority: 100)
        let pixel = SACNPriorityMerge.Source(levels: [5, 250, 9], priority: 100, slotPriorities: [0, 150, 100])
        XCTAssertEqual(SACNPriorityMerge.merge([desk, pixel], slots: 4), [100, 250, 100, 0])
        let quiet = SACNPriorityMerge.Source(levels: [255], priority: 200, slotPriorities: [])
        XCTAssertEqual(SACNPriorityMerge.merge([quiet], slots: 1), [0])
        let loud = SACNPriorityMerge.Source(levels: [7], priority: 0, slotPriorities: [255])
        let top = SACNPriorityMerge.Source(levels: [9], priority: 250)
        XCTAssertEqual(SACNPriorityMerge.merge([loud, top], slots: 1), [9])
    }
}
