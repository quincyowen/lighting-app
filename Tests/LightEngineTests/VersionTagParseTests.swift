import XCTest
@testable import LightEngine

final class VersionTagParseTests: XCTestCase {
    func testAccepted() {
        XCTAssertEqual(VersionTagParse.parse("v3"), 3)
        XCTAssertEqual(VersionTagParse.parse("V12"), 12)
        XCTAssertEqual(VersionTagParse.parse(" 7 "), 7)
        XCTAssertEqual(VersionTagParse.parse("v007"), 7)
    }

    func testRejected() {
        XCTAssertNil(VersionTagParse.parse("v"))
        XCTAssertNil(VersionTagParse.parse("3.1"))
        XCTAssertNil(VersionTagParse.parse("-1"))
        XCTAssertNil(VersionTagParse.parse("v1234567"))
        XCTAssertNil(VersionTagParse.parse(""))
    }
}
