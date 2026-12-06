import XCTest
@testable import LightEngine

final class QueryStringParseTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(QueryStringParse.parse("a=1&b=two+words"), ["a": "1", "b": "two words"])
        XCTAssertEqual(QueryStringParse.parse("?x=%2Flight%2Fgo&flag"), ["x": "/light/go", "flag": ""])
        XCTAssertEqual(QueryStringParse.parse("name=Walk%20In"), ["name": "Walk In"])
    }

    func testEdges() {
        XCTAssertEqual(QueryStringParse.parse("k=1&k=2"), ["k": "2"])
        XCTAssertEqual(QueryStringParse.parse(""), [:])
        XCTAssertEqual(QueryStringParse.parse("=v&&z="), ["z": ""])
        XCTAssertEqual(QueryStringParse.parse("e=a=b"), ["e": "a=b"])
    }
}
