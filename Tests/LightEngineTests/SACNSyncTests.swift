import XCTest
@testable import LightEngine

final class SACNSyncTests: XCTestCase {
    func testEncode() {
        let b = SACNSync.encode(cid: Array(1...20), sequence: 9, syncAddress: 7000)
        XCTAssertEqual(b.count, 49)
        XCTAssertEqual(Array(b[0...1]), [0x00, 0x10])
        XCTAssertEqual(Array(b[13...21]), [0, 0, 0, 0x70, 0x21, 0, 0, 0, 8])
        XCTAssertEqual(b[22], 1)
        XCTAssertEqual(b[37], 16)
        XCTAssertEqual(Array(b[38...48]), [0x70, 0x0B, 0, 0, 0, 1, 9, 0x1B, 0x58, 0, 0])
    }

    func testDecode() {
        let b = SACNSync.encode(cid: [], sequence: 200, syncAddress: 1)
        XCTAssertTrue(SACNSync.isSyncPacket(b))
        XCTAssertEqual(SACNSync.decode(b)?.sequence, 200)
        XCTAssertEqual(SACNSync.decode(b)?.syncAddress, 1)
        var data = b
        data[43] = 2
        XCTAssertFalse(SACNSync.isSyncPacket(data))
        XCTAssertNil(SACNSync.decode(data))
        XCTAssertNil(SACNSync.decode(Array(b.prefix(48))))
    }
}
