import XCTest
@testable import LightEngine

final class IDListParseTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(IDListParse.parse("1-4, 7", limit: 100), [1, 2, 3, 4, 7])
        XCTAssertEqual(IDListParse.parse("10-8,9", limit: 100), [8, 9, 10])
        XCTAssertEqual(IDListParse.parse(" 5 , 5 ,,", limit: 100), [5])
        XCTAssertEqual(IDListParse.parse("", limit: 100), [])
    }

    func testRejects() {
        XCTAssertNil(IDListParse.parse("1-3-5", limit: 100))
        XCTAssertNil(IDListParse.parse("a", limit: 100))
        XCTAssertNil(IDListParse.parse("0", limit: 100))
        XCTAssertNil(IDListParse.parse("1-500", limit: 100))
        XCTAssertNil(IDListParse.parse("1-3", limit: 2))
    }
}
