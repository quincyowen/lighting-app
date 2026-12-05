import XCTest
@testable import LightEngine

final class PaletteExtractTests: XCTestCase {
    func testMostCommonFirst() {
        let pixels = [[255, 0, 0], [255, 0, 0], [255, 0, 0], [0, 0, 255]]
        XCTAssertEqual(PaletteExtract.dominant(pixels: pixels, count: 2), ["#F80808", "#0808F8"])
        XCTAssertEqual(PaletteExtract.dominant(pixels: [[16, 16, 16], [17, 17, 17], [200, 100, 50]], count: 1), ["#181818"])
        XCTAssertEqual(PaletteExtract.dominant(pixels: pixels, count: 1), ["#F80808"])
    }

    func testTiesBadPixelsAndCounts() {
        XCTAssertEqual(PaletteExtract.dominant(pixels: [[0, 0, 0], [255, 255, 255]], count: 5), ["#080808", "#F8F8F8"])
        XCTAssertEqual(PaletteExtract.dominant(pixels: [[1, 2], [300, -5, 0]], count: 3), ["#F80808"])
        XCTAssertEqual(PaletteExtract.dominant(pixels: [[1, 2, 3]], count: 0), [])
        XCTAssertEqual(PaletteExtract.dominant(pixels: [], count: 2), [])
    }
}
