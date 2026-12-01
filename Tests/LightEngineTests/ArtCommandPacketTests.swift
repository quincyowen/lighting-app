import XCTest
@testable import LightEngine

final class ArtCommandPacketTests: XCTestCase {
    func testPacket() {
        let p = ArtCommandPacket.packet(esta: 0x1234, commands: [["SwoutText", "Playback"], ["bad"], ["SwinText", "Record"]])!
        XCTAssertEqual(Array(p[0..<16]), [65, 114, 116, 45, 78, 101, 116, 0, 0x00, 0x24, 0, 14, 0x12, 0x34, 0, 36])
        XCTAssertEqual(Array(p[16...]), Array("SwoutText=Playback&SwinText=Record&".utf8) + [0])
        XCTAssertEqual(ArtCommandPacket.packet(esta: 0, commands: [])!, Array("Art-Net".utf8) + [0, 0x00, 0x24, 0, 14, 0, 0, 0, 1, 0])
        XCTAssertNil(ArtCommandPacket.packet(esta: 0, commands: [["k", String(repeating: "v", count: 510)]]))
    }

    func testParse() {
        let p = ArtCommandPacket.packet(esta: 1, commands: [["SwoutText", "Play=Back"], ["A", ""]])!
        XCTAssertEqual(ArtCommandPacket.parse(p), [["SwoutText", "Play=Back"], ["A", ""]])
        let raw: [UInt8] = Array("Art-Net".utf8) + [0, 0x00, 0x24, 0, 14, 0, 0, 0, 20] + Array("&&x&k=v&".utf8)
        XCTAssertEqual(ArtCommandPacket.parse(raw), [["k", "v"]])
        var wrong = p
        wrong[9] = 0x50
        XCTAssertNil(ArtCommandPacket.parse(wrong))
        XCTAssertNil(ArtCommandPacket.parse([1, 2, 3]))
    }
}
