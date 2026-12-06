import XCTest
@testable import LightEngine

final class MCPUnknownKeysTests: XCTestCase {
    func testUnknown() {
        XCTAssertEqual(MCPUnknownKeys.unknown(["level": 1, "fixture": "w1", "lvl": 2], allowed: ["level", "fixture"]), ["lvl"])
        XCTAssertEqual(MCPUnknownKeys.unknown(["z": 1, "b": 2], allowed: []), ["b", "z"])
        XCTAssertEqual(MCPUnknownKeys.unknown([:], allowed: ["a"]), [])
    }

    func testMessage() {
        XCTAssertEqual(MCPUnknownKeys.message(tool: "set_level", unknown: ["lvl"], allowed: ["level", "fixture"]), "set_level: unknown argument lvl. Allowed: fixture, level")
        XCTAssertEqual(MCPUnknownKeys.message(tool: "go", unknown: ["b", "a"], allowed: []), "go: unknown arguments b, a. Allowed: none")
        XCTAssertNil(MCPUnknownKeys.message(tool: "go", unknown: [], allowed: ["x"]))
    }
}
