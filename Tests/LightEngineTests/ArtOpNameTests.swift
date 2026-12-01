import XCTest
@testable import LightEngine

final class ArtOpNameTests: XCTestCase {
    func testNames() {
        XCTAssertEqual(ArtOpName.opcode(lo: 0x00, hi: 0x50), 0x5000)
        XCTAssertEqual(ArtOpName.opcode(lo: 0x34, hi: 0x12), 0x1234)
        XCTAssertEqual(ArtOpName.name(0x5000), "ArtDmx")
        XCTAssertEqual(ArtOpName.name(0x2100), "ArtPollReply")
        XCTAssertEqual(ArtOpName.name(0x5200), "ArtSync")
        XCTAssertEqual(ArtOpName.name(0x8300), "ArtRdm")
        XCTAssertEqual(ArtOpName.name(0x9700), "ArtTimeCode")
        XCTAssertEqual(ArtOpName.name(0x1234), "Op 0x1234")
        XCTAssertEqual(ArtOpName.name(0xABCD), "Op 0xABCD")
        XCTAssertEqual(ArtOpName.name(-5), "Invalid")
        XCTAssertEqual(ArtOpName.name(0x10000), "Invalid")
    }
}
