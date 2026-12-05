import XCTest
@testable import LightEngine

final class MCPRecallPresetToolTests: XCTestCase {
    private func engine() throws -> Engine {
        var show = MCPRig.show()
        show.presets = [
            Preset(id: "p-blue", name: "Deep Blue", groupValues: ["washes": ["blue": CueCell(value: 1), "red": CueCell(value: 0)]]),
            Preset(id: "p-amber", name: "Amber", fixtureValues: ["m1": ["red": CueCell(value: 1), "green": CueCell(value: 0.5)]]),
        ]
        return try Engine(show: show)
    }

    func testRecallByNameAndID() throws {
        let e = try engine()
        XCTAssertEqual(MCPRecallPresetTool.call(e, ["preset": " deep blue "]), .ok("Recalled Deep Blue on 4 attribute(s)"))
        XCTAssertEqual(MCPRig.level(e, "w1", "blue"), 1)
        XCTAssertEqual(MCPRig.level(e, "w2", "red"), 0)
        XCTAssertEqual(MCPRecallPresetTool.call(e, ["preset": "p-amber"]), .ok("Recalled Amber on 2 attribute(s)"))
        XCTAssertEqual(MCPRig.level(e, "m1", "green"), 0.5)
    }

    func testErrors() throws {
        let e = try engine()
        XCTAssertTrue(MCPRecallPresetTool.call(e, [:]).isError)
        XCTAssertTrue(MCPRecallPresetTool.call(e, ["preset": 3]).isError)
        XCTAssertEqual(MCPRecallPresetTool.call(e, ["preset": "  "]), .fail("Name a preset"))
        XCTAssertEqual(MCPRecallPresetTool.call(e, ["preset": "green"]), .fail("No preset named green"))
        XCTAssertNil(MCPRig.level(e, "w1", "blue"))
    }
}
