import XCTest
@testable import LightEngine

final class PadPaletteTests: XCTestCase {
    let red = PadRGB(1, 0, 0)
    let green = PadRGB(0, 1, 0)
    let blue = PadRGB(0, 0, 1)

    func testFromPresetColors() {
        let p = PadPalette.fromPresetColors([red, red, blue])
        XCTAssertEqual(p.high, red)
        XCTAssertEqual(p.mid, blue)
        XCTAssertEqual(p.low, PadRGB(0.2, 0, 0))
        let three = PadPalette.fromPresetColors([green, blue, red])
        XCTAssertEqual(three, PadPalette(high: green, mid: blue, low: red))
        let single = PadPalette.fromPresetColors([blue])
        XCTAssertEqual(single.mid, PadRGB(0, 0, 0.5))
        XCTAssertEqual(single.low, PadRGB(0, 0, 0.2))
        let empty = PadPalette.fromPresetColors([])
        XCTAssertEqual(empty.high, PadRGB(1, 1, 1))
    }

    func testFromDMX() {
        let bytes: [UInt8] = [9, 255, 0, 0, 0, 255, 0, 0, 0, 255]
        XCTAssertEqual(PadPalette.fromDMX(bytes, start: 2), PadPalette(high: red, mid: green, low: blue))
        XCTAssertEqual(PadPalette.fromDMX([255, 0, 0], start: 1), PadPalette(high: red, mid: PadRGB(0, 0, 0), low: PadRGB(0, 0, 0)))
    }

    func testColorForLevel() {
        let p = PadPalette(high: red, mid: green, low: blue)
        XCTAssertEqual(p.color(level: 0), PadRGB(0, 0, 0))
        XCTAssertEqual(p.color(level: 0.1), blue)
        XCTAssertEqual(p.color(level: 0.5), green)
        XCTAssertEqual(p.color(level: 0.9), red)
        XCTAssertEqual(p.color(level: 4), red)
        XCTAssertEqual(p.color(level: -1), PadRGB(0, 0, 0))
    }
}
