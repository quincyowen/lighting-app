import XCTest
@testable import LightEngine

final class SysExFramerTests: XCTestCase {
    func testSplitAcrossFeeds() {
        var f = SysExFramer(maxLength: 64)
        XCTAssertEqual(f.feed([0x90, 1, 2, 0xF0, 0x7E, 0x00]), [])
        XCTAssertEqual(f.feed([0x06, 0xF8, 0x02, 0xF7, 0x05]), [[0xF0, 0x7E, 0x00, 0x06, 0x02, 0xF7]])
        XCTAssertEqual(f.feed([0xF0, 0xF7, 0xF0, 1, 0xF7]), [[0xF0, 0xF7], [0xF0, 1, 0xF7]])
    }

    func testDropped() {
        var f = SysExFramer(maxLength: 64)
        XCTAssertEqual(f.feed([0xF0, 1, 0x90, 2, 0xF7]), [])
        XCTAssertEqual(f.feed([0xF0, 1, 0xF0, 2, 0xF7]), [[0xF0, 2, 0xF7]])
        var short = SysExFramer(maxLength: 4)
        XCTAssertEqual(short.feed([0xF0, 1, 2, 0xF7]), [[0xF0, 1, 2, 0xF7]])
        XCTAssertEqual(short.feed([0xF0, 1, 2, 3, 0xF7, 0xF0, 9, 0xF7]), [[0xF0, 9, 0xF7]])
    }
}
