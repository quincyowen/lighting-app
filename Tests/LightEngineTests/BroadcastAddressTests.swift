import XCTest
@testable import LightEngine

final class BroadcastAddressTests: XCTestCase {
    func testBroadcast() {
        XCTAssertEqual(BroadcastAddress.broadcast(ip: "2.0.0.5", mask: "255.0.0.0"), "2.255.255.255")
        XCTAssertEqual(BroadcastAddress.broadcast(ip: "192.168.1.20", mask: "255.255.255.0"), "192.168.1.255")
        XCTAssertEqual(BroadcastAddress.broadcast(ip: "10.0.5.9", mask: "255.255.252.0"), "10.0.7.255")
    }

    func testRejects() {
        XCTAssertNil(BroadcastAddress.broadcast(ip: "192.168.1", mask: "255.255.255.0"))
        XCTAssertNil(BroadcastAddress.broadcast(ip: "192.168.1.300", mask: "255.255.255.0"))
        XCTAssertNil(BroadcastAddress.broadcast(ip: "192.168.1.2", mask: "abc"))
    }
}
