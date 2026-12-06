import XCTest
@testable import LightEngine

final class MCPEnumArgTests: XCTestCase {
    func testMatches() {
        XCTAssertEqual(MCPEnumArg.parse("Bounce", allowed: ["forward", "bounce"]), "bounce")
        XCTAssertEqual(MCPEnumArg.parse(" move-in-black ", allowed: ["moveInBlack"]), "moveInBlack")
        XCTAssertEqual(MCPEnumArg.parse("wrap_around", allowed: ["tracking", "WrapAround"]), "WrapAround")
    }

    func testRejects() {
        XCTAssertNil(MCPEnumArg.parse("RANDOM", allowed: ["forward"]))
        XCTAssertNil(MCPEnumArg.parse(3, allowed: ["3"]))
        XCTAssertNil(MCPEnumArg.parse("", allowed: [""]))
        XCTAssertNil(MCPEnumArg.parse(nil, allowed: ["a"]))
    }
}
