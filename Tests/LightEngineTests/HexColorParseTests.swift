import XCTest
@testable import LightEngine

final class HexColorParseTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(HexColorParse.parse("#F0A"), [255, 0, 170])
        XCTAssertEqual(HexColorParse.parse(" ff8000 "), [255, 128, 0])
        XCTAssertEqual(HexColorParse.parse("rgb(255, 0, 170)"), [255, 0, 170])
        XCTAssertEqual(HexColorParse.parse("RGB(1,2,3)"), [1, 2, 3])
        XCTAssertNil(HexColorParse.parse("rgb(256,0,0)"))
        XCTAssertNil(HexColorParse.parse("rgb(1,2)"))
        XCTAssertNil(HexColorParse.parse("#12345"))
        XCTAssertNil(HexColorParse.parse("#GGGGGG"))
        XCTAssertNil(HexColorParse.parse("##fff"))
        XCTAssertNil(HexColorParse.parse(""))
    }

    func testHex() {
        XCTAssertEqual(HexColorParse.hex([255, 0, 170]), "#FF00AA")
        XCTAssertEqual(HexColorParse.hex([300, -5, 16]), "#FF0010")
        XCTAssertEqual(HexColorParse.hex([1]), "#000000")
    }
}
