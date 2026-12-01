import XCTest
@testable import LightEngine

final class OSCTimetagTests: XCTestCase {
    func testFromUnix() {
        XCTAssertEqual(OSCTimetag.fromUnix(0), 0x83AA7E80_00000000)
        XCTAssertEqual(OSCTimetag.fromUnix(0.5), 0x83AA7E80_80000000)
        XCTAssertEqual(OSCTimetag.fromUnix(1764500000.25), 0xECD6A0A0_40000000)
        XCTAssertEqual(OSCTimetag.fromUnix(-3_000_000_000), 1)
    }

    func testToUnixAndBytes() {
        XCTAssertEqual(OSCTimetag.toUnix(0x83AA7E80_80000000), 0.5)
        XCTAssertNil(OSCTimetag.toUnix(1))
        XCTAssertEqual(OSCTimetag.bytes(0x83AA7E80_80000000), [0x83, 0xAA, 0x7E, 0x80, 0x80, 0, 0, 0])
        XCTAssertEqual(OSCTimetag.bytes(1), [0, 0, 0, 0, 0, 0, 0, 1])
    }
}
