import XCTest
@testable import LightEngine

final class FadeTimeTextTests: XCTestCase {
    func testParseUnits() {
        XCTAssertEqual(FadeTimeText.parse("2"), 2)
        XCTAssertEqual(FadeTimeText.parse("2s"), 2)
        XCTAssertEqual(FadeTimeText.parse(" 1.5 S "), 1.5)
        XCTAssertEqual(FadeTimeText.parse("500ms") ?? -1, 0.5, accuracy: 1e-9)
        XCTAssertEqual(FadeTimeText.parse("1:30"), 90)
        XCTAssertEqual(FadeTimeText.parse("1m"), 60)
    }

    func testParseRejects() {
        XCTAssertNil(FadeTimeText.parse("-1"))
        XCTAssertNil(FadeTimeText.parse("1:75"))
        XCTAssertNil(FadeTimeText.parse("fast"))
        XCTAssertNil(FadeTimeText.parse(""))
    }

    func testFormat() {
        XCTAssertEqual(FadeTimeText.format(2), "2s")
        XCTAssertEqual(FadeTimeText.format(1.5), "1.5s")
        XCTAssertEqual(FadeTimeText.format(0), "0s")
        XCTAssertEqual(FadeTimeText.format(-3), "0s")
        XCTAssertEqual(FadeTimeText.format(0.25), "0.3s")
        XCTAssertEqual(FadeTimeText.format(90), "1:30")
        XCTAssertEqual(FadeTimeText.format(125.4), "2:05")
    }
}
