import XCTest
@testable import LightEngine

final class MCPIntArgTests: XCTestCase {
    func testNumbersAndText() {
        XCTAssertEqual(MCPIntArg.parse(5), 5)
        XCTAssertEqual(MCPIntArg.parse(3.0), 3)
        XCTAssertEqual(MCPIntArg.parse(-7.0), -7)
        XCTAssertEqual(MCPIntArg.parse(" 42 "), 42)
    }

    func testRejects() {
        XCTAssertNil(MCPIntArg.parse(2.5))
        XCTAssertNil(MCPIntArg.parse("4.0"))
        XCTAssertNil(MCPIntArg.parse(true))
        XCTAssertNil(MCPIntArg.parse(Double.nan))
        XCTAssertNil(MCPIntArg.parse(nil))
    }
}
