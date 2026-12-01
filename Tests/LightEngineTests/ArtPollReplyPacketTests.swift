import XCTest
@testable import LightEngine

final class ArtPollReplyPacketTests: XCTestCase {
    func testLayout() {
        let p = ArtPollReplyPacket.packet(ip: [2, 0, 0, 10], mac: [0xAA, 0xBB, 0xCC, 1, 2, 3], shortName: "Lighting", longName: "Lighting App FOH", nodeReport: "#0001 [0000] OK", numPorts: 2)!
        XCTAssertEqual(p.count, 239)
        XCTAssertEqual(Array(p[0..<16]), [65, 114, 116, 45, 78, 101, 116, 0, 0x00, 0x21, 2, 0, 0, 10, 0x36, 0x19])
        XCTAssertEqual(Array(p[20..<22]), [0x00, 0xFF])
        XCTAssertEqual(Array(p[26..<35]), Array("Lighting".utf8) + [0])
        XCTAssertEqual(Array(p[44..<61]), Array("Lighting App FOH".utf8) + [0])
        XCTAssertEqual(Array(p[108..<124]), Array("#0001 [0000] OK".utf8) + [0])
        XCTAssertEqual(Array(p[172..<174]), [0, 2])
        XCTAssertEqual(p[200], 1)
        XCTAssertEqual(Array(p[201..<213]), [0xAA, 0xBB, 0xCC, 1, 2, 3, 2, 0, 0, 10, 1, 0x08])
        XCTAssertEqual(p[238], 0)
    }

    func testLimits() {
        let p = ArtPollReplyPacket.packet(ip: [10, 1, 2, 3], mac: [0, 0, 0, 0, 0, 0], shortName: "Ünicode-Name-Too-Long", longName: String(repeating: "L", count: 80), nodeReport: "", numPorts: 9)!
        XCTAssertEqual(Array(p[26..<44]), Array("?nicode-Name-Too-".utf8) + [0])
        XCTAssertEqual(p[106], 0x4C)
        XCTAssertEqual(p[107], 0)
        XCTAssertEqual(p[173], 4)
        XCTAssertEqual(ArtPollReplyPacket.packet(ip: [10, 1, 2, 3], mac: [0, 0, 0, 0, 0, 0], shortName: "", longName: "", nodeReport: "", numPorts: -1)![173], 0)
        XCTAssertNil(ArtPollReplyPacket.packet(ip: [10, 1, 2], mac: [0, 0, 0, 0, 0, 0], shortName: "", longName: "", nodeReport: "", numPorts: 1))
        XCTAssertNil(ArtPollReplyPacket.packet(ip: [10, 1, 2, 3], mac: [0, 0, 0], shortName: "", longName: "", nodeReport: "", numPorts: 1))
    }
}
