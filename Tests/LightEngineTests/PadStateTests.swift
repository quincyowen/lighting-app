import XCTest
@testable import LightEngine

final class PadStateTests: XCTestCase {
    let palette = PadPalette(high: PadRGB(1, 0, 0), mid: PadRGB(0, 1, 0), low: PadRGB(0, 0, 1))

    func testInitAndPaint() {
        var s = PadState(cols: 2, rows: 2, halfLife: 1)
        XCTAssertEqual(s.levels, [0, 0, 0, 0])
        s.paint([1, 0.5, 0, 0])
        s.paint([0.25, 0.75, 0, 0])
        XCTAssertEqual(s.levels, [1, 0.75, 0, 0])
    }

    func testTickAndClear() {
        var s = PadState(cols: 2, rows: 1, halfLife: 0.5)
        s.paint([1, 0.5])
        s.tick(dt: 0.5)
        XCTAssertEqual(s.levels, [0.5, 0.25])
        s.tick(dt: 0)
        XCTAssertEqual(s.levels, [0.5, 0.25])
        s.clear()
        XCTAssertEqual(s.levels, [0, 0])
    }

    func testColors() {
        var s = PadState(cols: 4, rows: 1, halfLife: 1)
        s.paint([1, 0.5, 0.25, 0])
        XCTAssertEqual(s.colors(palette), [PadRGB(1, 0, 0), PadRGB(0, 0.5, 0), PadRGB(0, 0, 0.25), PadRGB(0, 0, 0)])
    }

    func testIntensities() {
        var s = PadState(cols: 3, rows: 1, halfLife: 1)
        s.paint([1, 0.5, 0])
        XCTAssertEqual(s.intensities(base: [0.2, 0.8, 0.5], master: 0.5, mode: .htp), [0.5, 0.8, 0.5])
        XCTAssertEqual(s.intensities(base: [0.2, 0.8, 0.5], master: 0.5, mode: .ltp), [0.5, 0.25, 0.5])
    }
}
