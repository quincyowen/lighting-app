import XCTest
@testable import LightEngine

final class PixelUniverseSplitTests: XCTestCase {
    func testSpans() {
        XCTAssertEqual(PixelUniverseSplit.pixelsPerUniverse(channelsPerPixel: 3), 170)
        XCTAssertEqual(PixelUniverseSplit.pixelsPerUniverse(channelsPerPixel: 4), 128)
        XCTAssertEqual(PixelUniverseSplit.spans(pixels: 400, channelsPerPixel: 3, startUniverse: 5, startAddress: 1), [
            .init(universe: 5, address: 1, firstPixel: 0, pixelCount: 170),
            .init(universe: 6, address: 1, firstPixel: 170, pixelCount: 170),
            .init(universe: 7, address: 1, firstPixel: 340, pixelCount: 60),
        ])
        XCTAssertEqual(PixelUniverseSplit.spans(pixels: 10, channelsPerPixel: 4, startUniverse: 1, startAddress: 501), [
            .init(universe: 1, address: 501, firstPixel: 0, pixelCount: 3),
            .init(universe: 2, address: 1, firstPixel: 3, pixelCount: 7),
        ])
        XCTAssertEqual(PixelUniverseSplit.spans(pixels: 2, channelsPerPixel: 3, startUniverse: 1, startAddress: 511), [
            .init(universe: 2, address: 1, firstPixel: 0, pixelCount: 2),
        ])
        XCTAssertEqual(PixelUniverseSplit.spans(pixels: 2, channelsPerPixel: 3, startUniverse: 1, startAddress: 0), [])
    }

    func testLocation() {
        XCTAssertEqual(PixelUniverseSplit.location(pixel: 169, channelsPerPixel: 3, startUniverse: 1, startAddress: 1)?.address, 508)
        XCTAssertEqual(PixelUniverseSplit.location(pixel: 170, channelsPerPixel: 3, startUniverse: 1, startAddress: 1)?.universe, 2)
        XCTAssertEqual(PixelUniverseSplit.location(pixel: 171, channelsPerPixel: 3, startUniverse: 1, startAddress: 1)?.address, 4)
        XCTAssertNil(PixelUniverseSplit.location(pixel: -1, channelsPerPixel: 3, startUniverse: 1, startAddress: 1))
    }
}
