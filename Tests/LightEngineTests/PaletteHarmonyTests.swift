import XCTest
@testable import LightEngine

final class PaletteHarmonyTests: XCTestCase {
    func testComplement() {
        XCTAssertEqual(PaletteHarmony.complement("#FF0000"), "#00FFFF")
        XCTAssertEqual(PaletteHarmony.complement("#FF8800"), "#0077FF")
        XCTAssertEqual(PaletteHarmony.complement("#0000FF"), "#FFFF00")
        XCTAssertEqual(PaletteHarmony.complement("#336699"), "#996633")
        XCTAssertEqual(PaletteHarmony.complement("#808080"), "#808080")
        XCTAssertNil(PaletteHarmony.complement("nope"))
    }

    func testAnalogousAndTriad() {
        XCTAssertEqual(PaletteHarmony.analogous("#336699"), ["#339999", "#333399"])
        XCTAssertEqual(PaletteHarmony.triad("#336699"), ["#993366", "#669933"])
        XCTAssertEqual(PaletteHarmony.triad("#FF0000"), ["#00FF00", "#0000FF"])
        XCTAssertEqual(PaletteHarmony.triad("#0000FF"), ["#FF0000", "#00FF00"])
    }

    func testInvalidAndGrayInputs() {
        XCTAssertEqual(PaletteHarmony.triad("zzz"), [])
        XCTAssertEqual(PaletteHarmony.analogous("zzz"), [])
        XCTAssertEqual(PaletteHarmony.analogous("#808080"), ["#808080", "#808080"])
        XCTAssertEqual(PaletteHarmony.triad("#000000"), ["#000000", "#000000"])
    }
}
