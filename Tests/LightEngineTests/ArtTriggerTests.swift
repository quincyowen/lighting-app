import XCTest
@testable import LightEngine

final class ArtTriggerTests: XCTestCase {
    func testPacket() {
        let p = ArtTrigger.packet(oem: 0x12345, key: 1, subKey: 261)
        XCTAssertEqual(p.count, 530)
        XCTAssertEqual(Array(p[0..<8]), [0x41, 0x72, 0x74, 0x2D, 0x4E, 0x65, 0x74, 0x00])
        XCTAssertEqual(Array(p[8..<18]), [0x00, 0x99, 0, 14, 0, 0, 0x23, 0x45, 1, 5])
        XCTAssertEqual(p.last, 0)
    }

    func testParse() {
        XCTAssertEqual(ArtTrigger.parse(ArtTrigger.packet(oem: 0xFFFF, key: 2, subKey: 7)), [0xFFFF, 2, 7])
        var wrong = ArtTrigger.packet(oem: 1, key: 1, subKey: 1)
        wrong[9] = 0x50
        XCTAssertNil(ArtTrigger.parse(wrong))
        XCTAssertNil(ArtTrigger.parse(Array(ArtTrigger.packet(oem: 1, key: 1, subKey: 1).prefix(17))))
        XCTAssertEqual(ArtTrigger.keyName(1), "macro")
        XCTAssertEqual(ArtTrigger.keyName(9), "undefined")
    }
}
