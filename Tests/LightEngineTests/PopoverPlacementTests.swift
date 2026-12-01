import XCTest
@testable import LightEngine

final class PopoverPlacementTests: XCTestCase {
    let bounds: [Double] = [0, 0, 1000, 800]

    func testSides() {
        XCTAssertEqual(PopoverPlacement.place(anchor: [100, 100, 40, 20], size: [200, 100], bounds: bounds, gap: 8),
                       PopoverSpot(side: "below", x: 20, y: 128))
        XCTAssertEqual(PopoverPlacement.place(anchor: [500, 740, 40, 40], size: [200, 100], bounds: bounds, gap: 8),
                       PopoverSpot(side: "above", x: 420, y: 632))
        XCTAssertEqual(PopoverPlacement.place(anchor: [100, 0, 40, 760], size: [200, 100], bounds: bounds, gap: 8),
                       PopoverSpot(side: "right", x: 148, y: 330))
        XCTAssertEqual(PopoverPlacement.place(anchor: [900, 0, 40, 760], size: [200, 100], bounds: bounds, gap: 8),
                       PopoverSpot(side: "left", x: 692, y: 330))
    }

    func testClampAndFallback() {
        XCTAssertEqual(PopoverPlacement.place(anchor: [0, 0, 20, 20], size: [200, 100], bounds: bounds, gap: 4),
                       PopoverSpot(side: "below", x: 0, y: 24))
        XCTAssertEqual(PopoverPlacement.place(anchor: [0, 0, 1000, 800], size: [200, 100], bounds: bounds, gap: 4),
                       PopoverSpot(side: "below", x: 400, y: 700))
        XCTAssertEqual(PopoverPlacement.place(anchor: [0, 0], size: [200, 100], bounds: bounds, gap: 4),
                       PopoverSpot(side: "below", x: 0, y: 0))
    }
}
