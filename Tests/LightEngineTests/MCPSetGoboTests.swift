import XCTest
@testable import LightEngine

final class MCPSetGoboTests: XCTestCase {
    func testAttributesAndSet() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(e.goboAttributes(of: "m1"), ["gobo_wheel", "gobo_rotation"])
        XCTAssertEqual(e.goboAttributes(of: "w1"), [nil, nil])
        XCTAssertEqual(e.setGobo(targets: ["stage"], slot: 0.3, spin: nil), ["m1", "m2"])
        XCTAssertEqual(MCPRig.level(e, "m2", "gobo_wheel"), 0.3)
        XCTAssertNil(MCPRig.level(e, "m2", "gobo_rotation"))
        XCTAssertEqual(e.setGobo(targets: ["m1"], slot: nil, spin: 2), ["m1"])
        XCTAssertEqual(MCPRig.level(e, "m1", "gobo_rotation"), 1)
        XCTAssertEqual(e.setGobo(targets: ["washes"], slot: 0.5, spin: 0.5), [])
    }

    func testToolCall() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPSetGoboTool.call(e, ["targets": ["movers"], "spin": 0.1]), .ok("Gobo spin 0.10 on m1, m2"))
        XCTAssertEqual(MCPSetGoboTool.call(e, ["targets": ["m2"], "slot": 0.25, "spin": 0.05]), .ok("Gobo slot 0.25, spin 0.05 on m2"))
        XCTAssertEqual(MCPSetGoboTool.call(e, ["targets": ["movers"]]), .fail("Give slot or spin"))
        XCTAssertEqual(MCPSetGoboTool.call(e, ["targets": ["washes"], "slot": 0.5]), .fail("No gobo channels on: washes"))
        XCTAssertTrue(e.programmerEnabled)
    }
}
