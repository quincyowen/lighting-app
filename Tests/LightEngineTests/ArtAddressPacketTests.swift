import XCTest
@testable import LightEngine

final class ArtAddressPacketTests: XCTestCase {
    func testHeaderAndSwitches() {
        let p = ArtAddressPacket.packet(net: 3, subnet: 2, swOut: [0, nil, 15, 17], shortName: "Stage L", longName: "Stage Left Node", command: 0x04)
        XCTAssertEqual(p.count, 107)
        XCTAssertEqual(Array(p[0..<12]), [65, 114, 116, 45, 78, 101, 116, 0, 0x00, 0x60, 0, 14])
        XCTAssertEqual(p[12], 0x83)
        XCTAssertEqual(p[13], 0)
        XCTAssertEqual(Array(p[96..<104]), [0x7F, 0x7F, 0x7F, 0x7F, 0x80, 0x7F, 0x8F, 0x81])
        XCTAssertEqual(p[104], 0x82)
        XCTAssertEqual(p[105], 0xFF)
        XCTAssertEqual(p[106], 0x04)
        XCTAssertEqual(Array(p[14..<22]), Array("Stage L".utf8) + [0])
        XCTAssertEqual(Array(p[32..<48]), Array("Stage Left Node".utf8) + [0])
    }

    func testNoChangeAndNames() {
        let p = ArtAddressPacket.packet(net: nil, subnet: nil, swOut: [], shortName: "Pültbox-Node-Main-1", longName: "", command: 0)
        XCTAssertEqual(p[12], 0x7F)
        XCTAssertEqual(p[104], 0x7F)
        XCTAssertEqual(Array(p[100..<104]), [0x7F, 0x7F, 0x7F, 0x7F])
        XCTAssertEqual(Array(p[14..<32]), Array("P?ltbox-Node-Main".utf8) + [0])
        XCTAssertEqual(Array(p[32..<96]), [UInt8](repeating: 0, count: 64))
        XCTAssertEqual(ArtAddressPacket.packet(net: 200, subnet: 31, swOut: [], shortName: "", longName: "", command: 1)[12], 0x80 | (200 & 0x7F))
        XCTAssertEqual(ArtAddressPacket.packet(net: 200, subnet: 31, swOut: [], shortName: "", longName: "", command: 1)[104], 0x8F)
    }
}
