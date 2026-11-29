import XCTest
@testable import LightEngine

final class HuePaletteTests: XCTestCase {
    func testPalette() {
        XCTAssertEqual(HuePalette.normalize(-30), 330)
        XCTAssertEqual(HuePalette.normalize(720), 0)
        XCTAssertEqual(HuePalette.complementary(270), 90)
        XCTAssertEqual(HuePalette.triadic(300), [300, 60, 180])
        XCTAssertEqual(HuePalette.analogous(10), [340, 10, 40])
        XCTAssertEqual(HuePalette.analogous(10, spread: 15), [355, 10, 25])
        XCTAssertEqual(HuePalette.splitComplementary(240), [240, 30, 90])
    }
}
