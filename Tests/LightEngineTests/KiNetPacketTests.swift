import XCTest
@testable import LightEngine

final class KiNetPacketTests: XCTestCase {
    func testPacket() {
        let p = KiNetPacket.packet(dmx: [10, 20, 30], sequence: 0x01020304)
        XCTAssertEqual(p, [0x4A, 0xDC, 0x01, 0x04, 0x01, 0x00, 0x01, 0x01, 0x04, 0x03, 0x02, 0x01, 0, 0, 0, 0, 0xFF, 0xFF, 0xFF, 0xFF, 0, 10, 20, 30])
        XCTAssertEqual(KiNetPacket.packet(dmx: [UInt8](repeating: 7, count: 600), sequence: 0).count, 533)
    }

    func testParse() {
        XCTAssertEqual(KiNetPacket.parse(KiNetPacket.packet(dmx: [1, 2], sequence: 9)), [1, 2])
        XCTAssertEqual(KiNetPacket.parse(KiNetPacket.packet(dmx: [], sequence: 9)), [])
        var bad = KiNetPacket.packet(dmx: [1], sequence: 0)
        bad[6] = 0x02
        XCTAssertNil(KiNetPacket.parse(bad))
        var alt = KiNetPacket.packet(dmx: [1], sequence: 0)
        alt[20] = 0xCC
        XCTAssertNil(KiNetPacket.parse(alt))
        XCTAssertNil(KiNetPacket.parse([0x4A, 0xDC]))
    }
}
