import XCTest
@testable import LightEngine

final class RDMUIDTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(RDMUID.parse("4D41:0000002A"), [0x4D41, 42])
        XCTAssertEqual(RDMUID.parse(" 0001:abcdef01 "), [1, 0xABCDEF01])
        XCTAssertNil(RDMUID.parse("4d41:2a"))
        XCTAssertNil(RDMUID.parse("4D41-0000002A"))
        XCTAssertNil(RDMUID.parse("4D41:0000002G"))
        XCTAssertNil(RDMUID.parse("4D41:00000002:1"))
    }

    func testFormat() {
        XCTAssertEqual(RDMUID.format(manufacturer: 0x4D41, device: 42), "4D41:0000002A")
        XCTAssertEqual(RDMUID.format(manufacturer: 0, device: 0xFFFFFFFF), "0000:FFFFFFFF")
        XCTAssertNil(RDMUID.format(manufacturer: 70000, device: 1))
        XCTAssertNil(RDMUID.format(manufacturer: 1, device: -1))
    }

    func testBroadcast() {
        XCTAssertTrue(RDMUID.isBroadcast("FFFF:FFFFFFFF"))
        XCTAssertTrue(RDMUID.isBroadcast("4D41:ffffffff"))
        XCTAssertFalse(RDMUID.isBroadcast("4D41:00000001"))
        XCTAssertFalse(RDMUID.isBroadcast("x"))
    }
}
