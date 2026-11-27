import XCTest
@testable import LightEngine

final class PixelSamplerTests: XCTestCase {
    // 2x2 frame: top-left red, top-right green, bottom-left blue, bottom-right white.
    let frame: [UInt8] = [255, 0, 0, 255,   0, 255, 0, 255,
                          0, 0, 255, 255,   255, 255, 255, 255]

    func testAverage() {
        XCTAssertEqual(PixelSampler.average(rgba: frame, width: 2, height: 2, x: 0, y: 0, w: 1, h: 1), [0.5, 0.5, 0.5])
        XCTAssertEqual(PixelSampler.average(rgba: frame, width: 2, height: 2, x: 0, y: 0, w: 0.5, h: 0.5), [1, 0, 0])
        XCTAssertEqual(PixelSampler.average(rgba: frame, width: 2, height: 2, x: 0.9, y: 0.9, w: 0.01, h: 0.01), [1, 1, 1])
        XCTAssertEqual(PixelSampler.average(rgba: frame, width: 2, height: 2, x: 1, y: 0, w: 0, h: 0), [0, 1, 0])
        XCTAssertEqual(PixelSampler.average(rgba: [], width: 2, height: 2, x: 0, y: 0, w: 1, h: 1), [0, 0, 0])
    }

    func testGrid() {
        XCTAssertEqual(PixelSampler.grid(rgba: frame, width: 2, height: 2, cols: 2, rows: 1), [[0.5, 0, 0.5], [0.5, 1, 0.5]])
        XCTAssertEqual(PixelSampler.grid(rgba: frame, width: 2, height: 2, cols: 1, rows: 2), [[0.5, 0.5, 0], [0.5, 0.5, 1]])
    }
}