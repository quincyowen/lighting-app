import XCTest
@testable import LightEngine

final class StorageStripTests: XCTestCase {
    func testUnplaced() {
        let items: [StorageStrip.Item] = [.init(id: "Spot 2", number: 12), .init(id: "Wash 1", number: 1), .init(id: "Spot 1", number: 11), .init(id: "Par B", number: 5), .init(id: "Par A", number: 5)]
        XCTAssertEqual(StorageStrip.unplaced(items, placed: ["Spot 1"]).map { $0.id }, ["Wash 1", "Par A", "Par B", "Spot 2"])
        XCTAssertEqual(StorageStrip.unplaced([], placed: []), [])
    }

    func testSlots() {
        XCTAssertEqual(StorageStrip.slotX(2, origin: 10, slotWidth: 40, gap: 8), 106, accuracy: 1e-12)
        XCTAssertEqual(StorageStrip.slot(atX: 10, count: 3, origin: 10, slotWidth: 40, gap: 8), 0)
        XCTAssertEqual(StorageStrip.slot(atX: 49.9, count: 3, origin: 10, slotWidth: 40, gap: 8), 0)
        XCTAssertNil(StorageStrip.slot(atX: 50, count: 3, origin: 10, slotWidth: 40, gap: 8))
        XCTAssertEqual(StorageStrip.slot(atX: 58, count: 3, origin: 10, slotWidth: 40, gap: 8), 1)
        XCTAssertEqual(StorageStrip.slot(atX: 140, count: 3, origin: 10, slotWidth: 40, gap: 8), 2)
        XCTAssertNil(StorageStrip.slot(atX: 153, count: 3, origin: 10, slotWidth: 40, gap: 8))
        XCTAssertNil(StorageStrip.slot(atX: 154, count: 3, origin: 10, slotWidth: 40, gap: 8))
        XCTAssertNil(StorageStrip.slot(atX: 9, count: 3, origin: 10, slotWidth: 40, gap: 8))
    }
}
