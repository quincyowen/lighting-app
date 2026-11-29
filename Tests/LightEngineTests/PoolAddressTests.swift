import XCTest
@testable import LightEngine

final class PoolAddressTests: XCTestCase {
    func testParseFormat() {
        XCTAssertEqual(PoolAddress.parse("4.12"), [4, 12])
        XCTAssertEqual(PoolAddress.parse(" 1.1 "), [1, 1])
        XCTAssertNil(PoolAddress.parse("4"))
        XCTAssertNil(PoolAddress.parse("0.3"))
        XCTAssertNil(PoolAddress.parse("4.x"))
        XCTAssertNil(PoolAddress.parse("1.2.3"))
        XCTAssertEqual(PoolAddress.format(type: 2, slot: 7), "2.7")
    }

    func testPoolName() {
        XCTAssertEqual(PoolAddress.poolName(4), "Color")
        XCTAssertEqual(PoolAddress.poolName(9), "Video")
        XCTAssertEqual(PoolAddress.poolName(0), "")
    }
}
