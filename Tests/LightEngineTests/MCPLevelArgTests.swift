import XCTest
@testable import LightEngine

final class MCPLevelArgTests: XCTestCase {
    func testWordsAndPercents() {
        XCTAssertEqual(MCPLevelArg.parse("FULL"), 1)
        XCTAssertEqual(MCPLevelArg.parse(" off "), 0)
        XCTAssertEqual(MCPLevelArg.parse("50%") ?? -1, 0.5, accuracy: 1e-9)
        XCTAssertEqual(MCPLevelArg.parse("12.5 %") ?? -1, 0.125, accuracy: 1e-9)
        XCTAssertEqual(MCPLevelArg.parse("150%"), 1)
    }

    func testPlainNumbers() {
        XCTAssertEqual(MCPLevelArg.parse("0.5") ?? -1, 0.5, accuracy: 1e-9)
        XCTAssertEqual(MCPLevelArg.parse("75") ?? -1, 0.75, accuracy: 1e-9)
        XCTAssertEqual(MCPLevelArg.parse("1"), 1)
        XCTAssertEqual(MCPLevelArg.parse("-5"), 0)
    }

    func testRejectsNonLevels() {
        XCTAssertNil(MCPLevelArg.parse("bright"))
        XCTAssertNil(MCPLevelArg.parse(""))
        XCTAssertNil(MCPLevelArg.parse("nan"))
    }

    func testPercent() {
        XCTAssertEqual(MCPLevelArg.percent(0.5), "50%")
        XCTAssertEqual(MCPLevelArg.percent(0.333), "33%")
        XCTAssertEqual(MCPLevelArg.percent(2), "100%")
        XCTAssertEqual(MCPLevelArg.percent(-1), "0%")
    }
}
