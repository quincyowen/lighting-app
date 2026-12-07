import XCTest
@testable import LightEngine

final class DMXSlotRangeTests: XCTestCase {
    func testFits() {
        XCTAssertEqual(DMXSlotRange.range(start: 1, footprint: 16), 1...16)
        XCTAssertEqual(DMXSlotRange.range(start: 497, footprint: 16), 497...512)
        XCTAssertEqual(DMXSlotRange.range(start: 512, footprint: 1), 512...512)
    }

    func testDoesNotFit() {
        XCTAssertNil(DMXSlotRange.range(start: 498, footprint: 16))
        XCTAssertNil(DMXSlotRange.range(start: 0, footprint: 4))
        XCTAssertNil(DMXSlotRange.range(start: 10, footprint: 0))
    }
}
