import XCTest
@testable import LightEngine

final class HeadLayoutTests: XCTestCase {
    func testOffsets() {
        XCTAssertEqual(HeadLayout.offset(head: 0, channel: 0, master: 2, perHead: 4, heads: 6), 2)
        XCTAssertEqual(HeadLayout.offset(head: 5, channel: 3, master: 2, perHead: 4, heads: 6), 25)
        XCTAssertNil(HeadLayout.offset(head: 6, channel: 0, master: 2, perHead: 4, heads: 6))
        XCTAssertNil(HeadLayout.offset(head: 0, channel: 4, master: 2, perHead: 4, heads: 6))
        XCTAssertEqual(HeadLayout.footprint(master: 2, perHead: 4, heads: 6), 26)
        XCTAssertEqual(HeadLayout.footprint(master: -2, perHead: 3, heads: 4), 12)
    }

    func testLocate() {
        XCTAssertEqual(HeadLayout.locate(1, master: 2, perHead: 4, heads: 6), [-1, 1])
        XCTAssertEqual(HeadLayout.locate(9, master: 2, perHead: 4, heads: 6), [1, 3])
        XCTAssertEqual(HeadLayout.locate(25, master: 2, perHead: 4, heads: 6), [5, 3])
        XCTAssertNil(HeadLayout.locate(26, master: 2, perHead: 4, heads: 6))
        XCTAssertNil(HeadLayout.locate(-1, master: 2, perHead: 4, heads: 6))
        XCTAssertNil(HeadLayout.locate(3, master: 2, perHead: 0, heads: 6))
    }
}
