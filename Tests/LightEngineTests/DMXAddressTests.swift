import XCTest
@testable import LightEngine

final class DMXAddressTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(DMXAddress.parse("2.101"), [2, 101])
        XCTAssertEqual(DMXAddress.parse(" 613 "), [2, 101])
        XCTAssertEqual(DMXAddress.parse("1.512"), [1, 512])
        XCTAssertNil(DMXAddress.parse("1.513"))
        XCTAssertNil(DMXAddress.parse("0.5"))
        XCTAssertNil(DMXAddress.parse("1."))
        XCTAssertNil(DMXAddress.parse("x"))
        XCTAssertNil(DMXAddress.parse("0"))
    }

    func testConvert() {
        XCTAssertEqual(DMXAddress.absolute(universe: 2, address: 101), 613)
        XCTAssertEqual(DMXAddress.split(absolute: 512), [1, 512])
        XCTAssertEqual(DMXAddress.split(absolute: 513), [2, 1])
        XCTAssertEqual(DMXAddress.format(universe: 2, address: 1), "2.001")
    }
}
