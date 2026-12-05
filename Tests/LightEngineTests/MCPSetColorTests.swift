import XCTest
@testable import LightEngine

final class MCPSetColorTests: XCTestCase {
    func testSetColorOnGroups() throws {
        let e = try MCPRig.engine()
        try e.setProgrammer(fixture: "w1", attribute: "white", value: 1)
        XCTAssertEqual(try e.setColor(targets: ["washes", "hz"], hex: "#FF8000"), ["w1", "w2"])
        XCTAssertEqual(MCPRig.level(e, "w1", "red"), 1)
        XCTAssertEqual(MCPRig.level(e, "w2", "green")!, 128.0 / 255, accuracy: 1e-9)
        XCTAssertEqual(MCPRig.level(e, "w1", "blue"), 0)
        XCTAssertEqual(MCPRig.level(e, "w1", "white"), 0)
        XCTAssertNil(MCPRig.level(e, "hz", "red"))
        XCTAssertTrue(e.programmerEnabled)
        XCTAssertThrowsError(try e.setColor(targets: ["w1"], hex: "teal"))
    }

    func testToolCall() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPSetColorTool.spec.name, "set_color")
        XCTAssertEqual(MCPSetColorTool.call(e, ["targets": ["m1"], "hex": "00f"]), .ok("Set #0000FF on 1 fixture: m1"))
        XCTAssertEqual(MCPSetColorTool.call(e, ["targets": ["stage"], "hex": "#102030"]).text, "Set #102030 on 4 fixtures: w1, w2, m1, m2")
        XCTAssertEqual(MCPSetColorTool.call(e, ["targets": ["hz"], "hex": "#fff"]), .fail("No color channels on: hz"))
        XCTAssertEqual(MCPSetColorTool.call(e, ["targets": ["w1"]]), .fail("missing hex"))
        XCTAssertTrue(MCPSetColorTool.call(e, ["targets": ["w1"], "hex": "nope"]).isError)
    }
}
