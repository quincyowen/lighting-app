import XCTest
@testable import LightEngine

final class NDIPixelConvertTests: XCTestCase {
    func testBGRA() {
        XCTAssertEqual(NDIPixelConvert.bgraToRGBA([1, 2, 3, 4, 5, 6, 7, 8, 9]), [3, 2, 1, 4, 7, 6, 5, 8])
        XCTAssertEqual(NDIPixelConvert.bgraToRGBA([]), [])
    }

    func testUYVY() {
        XCTAssertEqual(NDIPixelConvert.uyvyToRGBA([128, 16, 128, 235], width: 2, height: 1), [0, 0, 0, 255, 255, 255, 255, 255])
        XCTAssertEqual(NDIPixelConvert.uyvyToRGBA([102, 63, 240, 63], width: 2, height: 1), [255, 1, 0, 255, 255, 1, 0, 255])
        XCTAssertEqual(NDIPixelConvert.uyvyToRGBA([90, 81, 240, 81], width: 2, height: 1, bt709: false), [254, 0, 0, 255, 254, 0, 0, 255])
        XCTAssertEqual(NDIPixelConvert.uyvyToRGBA([128, 126, 128, 126, 128, 16, 128, 16], width: 2, height: 2)?.count, 16)
        XCTAssertNil(NDIPixelConvert.uyvyToRGBA([128, 16, 128, 16], width: 1, height: 1))
        XCTAssertNil(NDIPixelConvert.uyvyToRGBA([128, 16, 128], width: 2, height: 1))
    }
}
