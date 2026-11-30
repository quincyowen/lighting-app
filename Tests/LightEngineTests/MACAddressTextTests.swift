import XCTest
@testable import LightEngine

final class MACAddressTextTests: XCTestCase {
    func testFormat() {
        XCTAssertEqual(MACAddressText.format([0x00, 0x1A, 0x2B, 0x3C, 0x4D, 0xFF]), "00:1A:2B:3C:4D:FF")
        XCTAssertNil(MACAddressText.format([1, 2, 3]))
    }

    func testParse() {
        XCTAssertEqual(MACAddressText.parse("00:1a:2b:3c:4d:ff"), [0x00, 0x1A, 0x2B, 0x3C, 0x4D, 0xFF])
        XCTAssertEqual(MACAddressText.parse(" 00-1A-2B-3C-4D-FF "), [0x00, 0x1A, 0x2B, 0x3C, 0x4D, 0xFF])
        XCTAssertNil(MACAddressText.parse("00:1A:2B-3C:4D:FF"))
        XCTAssertNil(MACAddressText.parse("00:1A:2B:3C:4D"))
        XCTAssertNil(MACAddressText.parse("00:1A:2B:3C:4D:F"))
        XCTAssertNil(MACAddressText.parse("00:1A:2B:3C:4D:GG"))
    }
}
