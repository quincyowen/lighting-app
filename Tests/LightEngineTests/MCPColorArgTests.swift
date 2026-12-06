import XCTest
@testable import LightEngine

final class MCPColorArgTests: XCTestCase {
    func testHex() {
        XCTAssertEqual(MCPColorArg.parse("#FF8800"), ArgRGB(r: 1, g: 136.0 / 255, b: 0))
        XCTAssertEqual(MCPColorArg.parse(" f80 "), ArgRGB(r: 1, g: 136.0 / 255, b: 0))
        XCTAssertNil(MCPColorArg.parse("#GG0000"))
        XCTAssertNil(MCPColorArg.parse("#12345"))
        XCTAssertNil(MCPColorArg.parse(true))
    }

    func testObjectsAndArrays() {
        XCTAssertEqual(MCPColorArg.parse(["r": 1, "g": 0.5, "b": 0] as [String: Any]), ArgRGB(r: 1, g: 0.5, b: 0))
        XCTAssertEqual(MCPColorArg.parse(["r": 255, "g": 0, "b": 51] as [String: Any]), ArgRGB(r: 1, g: 0, b: 0.2))
        XCTAssertEqual(MCPColorArg.parse([0, 128, 255] as [Any]), ArgRGB(r: 0, g: 128.0 / 255, b: 1))
        XCTAssertNil(MCPColorArg.parse([0.1, 0.2] as [Any]))
        XCTAssertNil(MCPColorArg.parse(["r": 1, "g": 1] as [String: Any]))
        XCTAssertNil(MCPColorArg.parse(["r": -1, "g": 0, "b": 0] as [String: Any]))
        XCTAssertNil(MCPColorArg.parse([300, 0, 0] as [Any]))
        XCTAssertNil(MCPColorArg.parse([true, 0, 0] as [Any]))
    }
}
