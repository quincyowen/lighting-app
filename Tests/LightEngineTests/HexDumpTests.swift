import XCTest
@testable import LightEngine

final class HexDumpTests: XCTestCase {
    func testLines() {
        XCTAssertEqual(HexDump.lines([0, 255, 16, 1, 2], perLine: 2), ["001: 00 FF", "003: 10 01", "005: 02"])
        XCTAssertEqual(HexDump.lines([]), [])
        XCTAssertEqual(HexDump.lines([UInt8](repeating: 171, count: 17)).last, "017: AB")
        XCTAssertEqual(HexDump.lines([7, 8], perLine: 0), ["001: 07", "002: 08"])
    }
}
