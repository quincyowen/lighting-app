import XCTest
@testable import LightEngine

final class IPKindTests: XCTestCase {
    func testKind() {
        XCTAssertEqual(IPKind.kind("169.254.10.3"), "link-local")
        XCTAssertEqual(IPKind.kind(" 192.168.1.20 "), "private")
        XCTAssertEqual(IPKind.kind("10.0.0.5"), "private")
        XCTAssertEqual(IPKind.kind("172.16.0.1"), "private")
        XCTAssertEqual(IPKind.kind("172.32.0.1"), "public")
        XCTAssertEqual(IPKind.kind("2.0.0.10"), "public")
        XCTAssertEqual(IPKind.kind("127.0.0.1"), "loopback")
        XCTAssertEqual(IPKind.kind("239.255.0.1"), "multicast")
        XCTAssertEqual(IPKind.kind("255.255.255.255"), "reserved")
        XCTAssertEqual(IPKind.kind("0.0.0.0"), "invalid")
        XCTAssertEqual(IPKind.kind("1.2.3"), "invalid")
        XCTAssertEqual(IPKind.kind("1.2.3.256"), "invalid")
        XCTAssertEqual(IPKind.kind("1.2.3.x"), "invalid")
        XCTAssertEqual(IPKind.kind("1..3.4"), "invalid")
        XCTAssertEqual(IPKind.kind("1.2.3.0004"), "invalid")
    }
}
