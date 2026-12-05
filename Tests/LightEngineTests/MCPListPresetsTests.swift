import XCTest
@testable import LightEngine

final class MCPListPresetsTests: XCTestCase {
    private func engine() throws -> Engine {
        var show = MCPRig.show()
        show.presets = [
            Preset(id: "p-blue", name: "Deep Blue", groupValues: ["washes": ["blue": CueCell(value: 1)]], folder: "Song"),
            Preset(id: "p-amber", name: "Amber", fixtureValues: ["m1": ["red": CueCell(value: 1)]], live: true),
        ]
        return try Engine(show: show)
    }

    func testListsAndFilters() throws {
        let e = try engine()
        XCTAssertEqual(
            MCPListPresetsTool.call(e, [:]),
            .ok("p-blue: Deep Blue, 1 group(s), in Song\np-amber: Amber, 1 fixture(s), live")
        )
        XCTAssertEqual(MCPListPresetsTool.call(e, ["match": " AMB "]), .ok("p-amber: Amber, 1 fixture(s), live"))
        XCTAssertEqual(MCPListPresetsTool.call(e, ["match": "nope"]), .ok("No presets"))
        XCTAssertEqual(MCPListPresetsTool.call(try MCPRig.engine(), [:]), .ok("No presets"))
        XCTAssertTrue(MCPListPresetsTool.call(e, ["match": 4]).isError)
    }

    func testRecallIsRegistered() throws {
        let e = try engine()
        XCTAssertEqual(MCPToolRegistry.call(e, name: "recall_preset", args: ["preset": "deep blue"]), .ok("Recalled Deep Blue on 2 attribute(s)"))
        XCTAssertEqual(MCPRig.level(e, "w1", "blue"), 1)
        XCTAssertEqual(MCPToolRegistry.call(e, name: "list_presets", args: ["match": "blue"]).text, "p-blue: Deep Blue, 1 group(s), in Song")
    }
}
