import XCTest
@testable import LightEngine

final class PatchAddressParseTests: XCTestCase {
    func testForms() {
        XCTAssertEqual(PatchAddressParse.parse("2.045"), PatchAddress(universe: 2, channel: 45))
        XCTAssertEqual(PatchAddressParse.parse("2/45"), PatchAddress(universe: 2, channel: 45))
        XCTAssertEqual(PatchAddressParse.parse(" 3:512 "), PatchAddress(universe: 3, channel: 512))
        XCTAssertEqual(PatchAddressParse.parse("45"), PatchAddress(universe: 1, channel: 45))
    }

    func testRejects() {
        XCTAssertNil(PatchAddressParse.parse("1.513"))
        XCTAssertNil(PatchAddressParse.parse("0.10"))
        XCTAssertNil(PatchAddressParse.parse("abc"))
        XCTAssertNil(PatchAddressParse.parse("1."))
        XCTAssertNil(PatchAddressParse.parse(""))
        XCTAssertNil(PatchAddressParse.parse("0"))
    }
}
