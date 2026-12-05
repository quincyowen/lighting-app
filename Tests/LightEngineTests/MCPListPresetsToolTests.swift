import XCTest
@testable import LightEngine

final class MCPListPresetsToolTests: XCTestCase {
    private func engine(_ presets: [Preset]) throws -> Engine {
        var show = MCPRig.show()
        show.presets = presets
        return try Engine(show: show)
    }

    private let presets = [
        Preset(id: "p-blue", name: "Deep Blue", groupValues: ["washes": ["blue": CueCell(value: 1), "red": CueCell(value: 0)]], live: true),
        Preset(id: "p-amber", name: "Amber", fixtureValues: ["m1": ["red": CueCell(value: 1)]], folder: "Warm"),
        Preset(id: "p-x", name: "Ghost", groupValues: ["washes": ["pan": CueCell(value: 0.5)]], folder: ""),
    ]

    func testLineFormat() {
        XCTAssertEqual(MCPListPresetsTool.line(presets[0], attributes: 4), "p-blue Deep Blue: 4 attribute(s), live")
        XCTAssertEqual(MCPListPresetsTool.line(presets[1], attributes: 1), "p-amber Amber: 1 attribute(s), folder Warm")
        XCTAssertEqual(MCPListPresetsTool.line(presets[2], attributes: 0), "p-x Ghost: 0 attribute(s)")
    }

    func testListAndFilter() throws {
        let e = try engine(presets)
        XCTAssertEqual(MCPListPresetsTool.call(e, [:]), .ok("p-blue Deep Blue: 4 attribute(s), live\np-amber Amber: 1 attribute(s), folder Warm\np-x Ghost: 0 attribute(s)"))
        XCTAssertEqual(MCPListPresetsTool.call(e, ["match": " AMB "]), .ok("p-amber Amber: 1 attribute(s), folder Warm"))
        XCTAssertEqual(MCPListPresetsTool.call(e, ["match": "zzz"]), .ok("No presets match"))
        XCTAssertTrue(MCPListPresetsTool.call(e, ["match": 5]).isError)
    }

    func testEmptyShow() throws {
        XCTAssertEqual(MCPListPresetsTool.call(try engine([]), [:]), .ok("No presets in this show"))
    }
}
