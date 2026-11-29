import XCTest
@testable import LightEngine

final class StreamDeckLayoutTests: XCTestCase {
    func testGrid() {
        XCTAssertEqual(StreamDeckLayout.keyCount(.mini), 6)
        XCTAssertEqual(StreamDeckLayout.keyCount(.original), 15)
        XCTAssertEqual(StreamDeckLayout.keyCount(.xl), 32)
        XCTAssertEqual(StreamDeckLayout.keyCount(.plus), 8)
        XCTAssertEqual(StreamDeckLayout.position(key: 7, model: .original)?.row, 1)
        XCTAssertEqual(StreamDeckLayout.position(key: 7, model: .original)?.column, 2)
        XCTAssertNil(StreamDeckLayout.position(key: 15, model: .original))
        XCTAssertEqual(StreamDeckLayout.key(row: 3, column: 7, model: .xl), 31)
        XCTAssertNil(StreamDeckLayout.key(row: 0, column: 3, model: .mini))
    }

    func testPaging() {
        XCTAssertEqual(StreamDeckLayout.pageCount(buttonCount: 15, model: .original), 1)
        XCTAssertEqual(StreamDeckLayout.navigationKeys(buttonCount: 15, model: .original), [])
        XCTAssertEqual(StreamDeckLayout.pageCount(buttonCount: 16, model: .original), 2)
        XCTAssertEqual(StreamDeckLayout.navigationKeys(buttonCount: 16, model: .original), [13, 14])
        XCTAssertEqual(StreamDeckLayout.page(of: 13, buttonCount: 16, model: .original)?.page, 1)
        XCTAssertEqual(StreamDeckLayout.page(of: 13, buttonCount: 16, model: .original)?.key, 0)
        XCTAssertEqual(StreamDeckLayout.pageCount(buttonCount: 40, model: .mini), 10)
        XCTAssertEqual(StreamDeckLayout.pageCount(buttonCount: 0, model: .xl), 1)
        XCTAssertNil(StreamDeckLayout.page(of: 16, buttonCount: 16, model: .original))
    }
}
