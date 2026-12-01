import XCTest
@testable import LightEngine

final class FadeDelayParseTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(FadeDelayParse.parse("2/5"), [2, 5])
        XCTAssertEqual(FadeDelayParse.parse("3"), [3, 3])
        XCTAssertEqual(FadeDelayParse.parse(" 1.5 / 0 "), [1.5, 0])
        XCTAssertNil(FadeDelayParse.parse(""))
        XCTAssertNil(FadeDelayParse.parse("a"))
        XCTAssertNil(FadeDelayParse.parse("1/2/3"))
        XCTAssertNil(FadeDelayParse.parse("-1"))
        XCTAssertNil(FadeDelayParse.parse("2/"))
    }
}
