import XCTest
@testable import LightEngine

final class HexBytesTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(HexBytes.parse("F0 7F 01"), [0xF0, 0x7F, 0x01])
        XCTAssertEqual(HexBytes.parse("0xf0,0X7f\n02"), [0xF0, 0x7F, 0x02])
        XCTAssertEqual(HexBytes.parse("f07f"), [0xF0, 0x7F])
        XCTAssertEqual(HexBytes.parse("  "), [])
        XCTAssertNil(HexBytes.parse("F"))
        XCTAssertNil(HexBytes.parse("GG"))
        XCTAssertNil(HexBytes.parse("0x"))
    }

    func testFormat() {
        XCTAssertEqual(HexBytes.format([0xF0, 0x0A, 0xF7]), "F0 0A F7")
        XCTAssertEqual(HexBytes.format([]), "")
    }
}
