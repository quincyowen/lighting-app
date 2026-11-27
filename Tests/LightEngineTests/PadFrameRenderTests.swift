import XCTest
@testable import LightEngine

final class PadFrameRenderTests: XCTestCase {
    func testSize() {
        XCTAssertEqual(PadFrameRender.size(cols: 8, rows: 4, scale: 10), [80, 40])
        XCTAssertEqual(PadFrameRender.size(cols: 8, rows: 4, scale: 0), [8, 4])
    }

    func testScaleOne() {
        let px = PadFrameRender.rgba(colors: [PadRGB(1, 0, 0), PadRGB(0, 0.5, 1)], cols: 2, rows: 1, scale: 1)
        XCTAssertEqual(px, [255, 0, 0, 255, 0, 128, 255, 255])
    }

    func testScaleTwo() {
        let px = PadFrameRender.rgba(colors: [PadRGB(1, 0, 0), PadRGB(0, 0.5, 1)], cols: 2, rows: 1, scale: 2)
        XCTAssertEqual(px.count, 32)
        XCTAssertEqual(Array(px[0..<4]), [255, 0, 0, 255])
        XCTAssertEqual(Array(px[8..<12]), [0, 128, 255, 255])
        XCTAssertEqual(Array(px[16..<20]), [255, 0, 0, 255])
        XCTAssertEqual(Array(px[28..<32]), [0, 128, 255, 255])
    }

    func testMissingAndClamped() {
        XCTAssertEqual(PadFrameRender.rgba(colors: [], cols: 1, rows: 1, scale: 1), [0, 0, 0, 255])
        XCTAssertEqual(PadFrameRender.rgba(colors: [PadRGB(2, -1, 0.2)], cols: 1, rows: 1, scale: 1), [255, 0, 51, 255])
    }
}
