import XCTest
@testable import LightEngine

final class GoboIdParseTests: XCTestCase {
    func testAccepted() {
        XCTAssertEqual(GoboIdParse.slot("Gobo 7"), 7)
        XCTAssertEqual(GoboIdParse.slot("gobo-07"), 7)
        XCTAssertEqual(GoboIdParse.slot("G12"), 12)
        XCTAssertEqual(GoboIdParse.slot(" #3 "), 3)
        XCTAssertEqual(GoboIdParse.slot("7"), 7)
        XCTAssertEqual(GoboIdParse.slot("gobo_255"), 255)
    }

    func testRejected() {
        XCTAssertNil(GoboIdParse.slot("gobo"))
        XCTAssertNil(GoboIdParse.slot("gobo 0"))
        XCTAssertNil(GoboIdParse.slot("g 1000"))
        XCTAssertNil(GoboIdParse.slot("go 3"))
        XCTAssertNil(GoboIdParse.slot("7a"))
        XCTAssertNil(GoboIdParse.slot(""))
        XCTAssertNil(GoboIdParse.slot("gobo 256"))
    }
}
