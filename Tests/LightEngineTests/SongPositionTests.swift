import XCTest
@testable import LightEngine

final class SongPositionTests: XCTestCase {
    func testPosition() {
        XCTAssertEqual(SongPosition.sixteenths(lsb: 0, msb: 1), 128)
        XCTAssertEqual(SongPosition.sixteenths(lsb: 0xFF, msb: 0), 127)
        XCTAssertEqual(SongPosition.text(lsb: 0, msb: 0), "1.1.1")
        XCTAssertEqual(SongPosition.text(lsb: 5, msb: 0), "1.2.2")
        XCTAssertEqual(SongPosition.text(lsb: 16, msb: 0), "2.1.1")
        XCTAssertEqual(SongPosition.text(lsb: 0, msb: 1), "9.1.1")
        XCTAssertEqual(SongPosition.text(lsb: 0x7F, msb: 0x7F), "1024.4.4")
        XCTAssertEqual(SongPosition.text(lsb: 0xFF, msb: 0), SongPosition.text(lsb: 0x7F, msb: 0))
    }
}
