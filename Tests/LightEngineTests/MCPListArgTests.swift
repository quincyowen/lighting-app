import XCTest
@testable import LightEngine

final class MCPListArgTests: XCTestCase {
    func testArraysAndText() {
        XCTAssertEqual(MCPListArg.parse(["washes", " movers "]), ["washes", "movers"])
        XCTAssertEqual(MCPListArg.parse(["a", "", "b"] as [Any]), ["a", "b"])
        XCTAssertEqual(MCPListArg.parse("w1, w2,,w3"), ["w1", "w2", "w3"])
        XCTAssertEqual(MCPListArg.parse(""), [])
    }

    func testRejects() {
        XCTAssertNil(MCPListArg.parse([1, 2]))
        XCTAssertNil(MCPListArg.parse(["a", 3] as [Any]))
        XCTAssertNil(MCPListArg.parse(5))
        XCTAssertNil(MCPListArg.parse(nil))
    }
}
