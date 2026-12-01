import XCTest
@testable import LightEngine

final class RDMChecksumTests: XCTestCase {
    func testChecksum() {
        XCTAssertEqual(RDMChecksum.checksum([0xCC, 0x01, 0x18]), [0x00, 0xE5])
        XCTAssertEqual(RDMChecksum.checksum((0...255).map { UInt8($0) }), [0x7F, 0x80])
        XCTAssertEqual(RDMChecksum.checksum([UInt8](repeating: 0xFF, count: 300)), [0x2A, 0xD4])
        XCTAssertEqual(RDMChecksum.checksum([]), [0, 0])
    }

    func testVerify() {
        XCTAssertTrue(RDMChecksum.verify([0xCC, 0x01, 0x18, 0x00, 0xE5]))
        XCTAssertFalse(RDMChecksum.verify([0xCC, 0x01, 0x18, 0x00, 0xE6]))
        XCTAssertFalse(RDMChecksum.verify([0x00, 0x00]))
    }
}
