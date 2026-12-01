import XCTest
@testable import LightEngine

final class UniverseColorTests: XCTestCase {
    func testHex() {
        XCTAssertEqual(UniverseColor.palette.count, 8)
        XCTAssertEqual(UniverseColor.hex(universe: 1), "#E53935")
        XCTAssertEqual(UniverseColor.hex(universe: 8), "#D81B60")
        XCTAssertEqual(UniverseColor.hex(universe: 9), "#E53935")
        XCTAssertEqual(UniverseColor.hex(universe: 14), "#1E88E5")
        XCTAssertEqual(UniverseColor.hex(universe: 0), "#9E9E9E")
    }
}
