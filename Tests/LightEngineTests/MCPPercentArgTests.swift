import XCTest
@testable import LightEngine

final class MCPPercentArgTests: XCTestCase {
    func testForms() {
        XCTAssertEqual(MCPPercentArg.parse(0.5), 0.5)
        XCTAssertEqual(MCPPercentArg.parse(75), 0.75)
        XCTAssertEqual(MCPPercentArg.parse(1), 1)
        XCTAssertEqual(MCPPercentArg.parse("40%"), 0.4)
        XCTAssertEqual(MCPPercentArg.parse(" 0.25 "), 0.25)
        XCTAssertEqual(try XCTUnwrap(MCPPercentArg.parse("0.5%")), 0.005, accuracy: 1e-12)
    }

    func testClampAndRejects() {
        XCTAssertEqual(MCPPercentArg.parse("150"), 1)
        XCTAssertNil(MCPPercentArg.parse(-0.1))
        XCTAssertNil(MCPPercentArg.parse("abc"))
        XCTAssertNil(MCPPercentArg.parse(true))
        XCTAssertNil(MCPPercentArg.parse(nil))
    }
}
