import XCTest
@testable import LightEngine

final class PixelOrderTests: XCTestCase {
    func testChannels() {
        XCTAssertEqual(PixelOrder.channels("grb"), 3)
        XCTAssertEqual(PixelOrder.channels("GRBW"), 4)
        XCTAssertNil(PixelOrder.channels("RGG"))
        XCTAssertNil(PixelOrder.channels("RG"))
        XCTAssertNil(PixelOrder.channels("RGBX"))
        XCTAssertNil(PixelOrder.channels("RGBWW"))
    }

    func testBytes() {
        XCTAssertEqual(PixelOrder.bytes([[1, 0.5, 0]], order: "GRB"), [128, 255, 0])
        XCTAssertEqual(PixelOrder.bytes([[0.2, 0.4, 0.6], [1, 0, 0]], order: "BRG"), [153, 51, 102, 0, 255, 0])
        XCTAssertEqual(PixelOrder.bytes([[1, 1, 0.5]], order: "rgbw"), [128, 128, 0, 128])
        XCTAssertEqual(PixelOrder.bytes([[2, -1]], order: "RGB"), [255, 0, 0])
        XCTAssertNil(PixelOrder.bytes([[1, 1, 1]], order: "RGX"))
    }
}
