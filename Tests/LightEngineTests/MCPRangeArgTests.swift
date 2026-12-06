import XCTest
@testable import LightEngine

final class MCPRangeArgTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(MCPRangeArg.parse(5, lo: 0, hi: 10), 5)
        XCTAssertEqual(MCPRangeArg.parse("2.5", lo: 0, hi: 10), 2.5)
        XCTAssertEqual(MCPRangeArg.parse(10.0, lo: 0, hi: 10), 10)
        XCTAssertNil(MCPRangeArg.parse(11, lo: 0, hi: 10))
        XCTAssertNil(MCPRangeArg.parse(true, lo: 0, hi: 1))
        XCTAssertNil(MCPRangeArg.parse("x", lo: 0, hi: 1))
    }

    func testError() {
        XCTAssertEqual(MCPRangeArg.error(name: "fade", lo: 0, hi: 60), "fade must be between 0 and 60")
        XCTAssertEqual(MCPRangeArg.error(name: "level", lo: 0, hi: 0.5), "level must be between 0 and 0.5")
    }
}
