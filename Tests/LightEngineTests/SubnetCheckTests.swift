import XCTest
@testable import LightEngine

final class SubnetCheckTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(SubnetCheck.parse(" 192.168.1.20 "), [192, 168, 1, 20])
        XCTAssertNil(SubnetCheck.parse("256.1.1.1"))
        XCTAssertNil(SubnetCheck.parse("1.2.3"))
        XCTAssertNil(SubnetCheck.parse("1.2.3.x"))
        XCTAssertNil(SubnetCheck.parse("1..2.3"))
        XCTAssertNil(SubnetCheck.parse("1.2.3.0004"))
        XCTAssertNil(SubnetCheck.parse("1.2.3.+4"))
    }

    func testSubnets() {
        XCTAssertTrue(SubnetCheck.sameSubnet("2.0.0.10", "2.0.0.99", mask: "255.0.0.0"))
        XCTAssertFalse(SubnetCheck.sameSubnet("192.168.1.5", "192.168.2.5", mask: "255.255.255.0"))
        XCTAssertFalse(SubnetCheck.sameSubnet("192.168.1.5", "bad", mask: "255.255.255.0"))
        XCTAssertEqual(SubnetCheck.prefixLength("255.255.255.0"), 24)
        XCTAssertEqual(SubnetCheck.prefixLength("255.255.240.0"), 20)
        XCTAssertEqual(SubnetCheck.prefixLength("0.0.0.0"), 0)
        XCTAssertNil(SubnetCheck.prefixLength("255.0.255.0"))
    }

    func testHint() {
        XCTAssertEqual(SubnetCheck.artNetHint("2.1.2.3"), "Art-Net 2.x")
        XCTAssertEqual(SubnetCheck.artNetHint("10.0.0.5"), "Art-Net 10.x")
        XCTAssertEqual(SubnetCheck.artNetHint("192.168.0.1"), "custom")
        XCTAssertEqual(SubnetCheck.artNetHint("nope"), "invalid")
    }
}
