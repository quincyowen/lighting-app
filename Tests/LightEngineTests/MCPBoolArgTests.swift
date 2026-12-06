import XCTest
@testable import LightEngine

final class MCPBoolArgTests: XCTestCase {
    func testBoolsNumbersAndText() {
        XCTAssertEqual(MCPBoolArg.parse(true), true)
        XCTAssertEqual(MCPBoolArg.parse(false), false)
        XCTAssertEqual(MCPBoolArg.parse(0), false)
        XCTAssertEqual(MCPBoolArg.parse(1.0), true)
        XCTAssertEqual(MCPBoolArg.parse(" YES "), true)
        XCTAssertEqual(MCPBoolArg.parse("off"), false)
    }

    func testRejects() {
        XCTAssertNil(MCPBoolArg.parse(2))
        XCTAssertNil(MCPBoolArg.parse(0.5))
        XCTAssertNil(MCPBoolArg.parse("maybe"))
        XCTAssertNil(MCPBoolArg.parse(nil))
        XCTAssertNil(MCPBoolArg.parse(["on"]))
    }
}
