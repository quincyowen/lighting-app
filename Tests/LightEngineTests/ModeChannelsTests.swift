import XCTest
@testable import LightEngine

final class ModeChannelsTests: XCTestCase {
    func testCount() {
        XCTAssertEqual(ModeChannels.count("16ch"), 16)
        XCTAssertEqual(ModeChannels.count("Mode 2 (16CH)"), 16)
        XCTAssertEqual(ModeChannels.count("8-Channel"), 8)
        XCTAssertEqual(ModeChannels.count("Extended 24 ch"), 24)
        XCTAssertEqual(ModeChannels.count("4 chan 2ch"), 4)
        XCTAssertEqual(ModeChannels.count("Chase 3, 7ch"), 7)
        XCTAssertNil(ModeChannels.count("Basic"))
        XCTAssertNil(ModeChannels.count("Chase 3"))
        XCTAssertNil(ModeChannels.count("ch 12"))
        XCTAssertNil(ModeChannels.count("16  ch"))
        XCTAssertNil(ModeChannels.count(""))
    }
}
