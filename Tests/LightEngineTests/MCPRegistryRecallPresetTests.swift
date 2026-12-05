import XCTest
@testable import LightEngine

final class MCPRegistryRecallPresetTests: XCTestCase {
    private func engine() throws -> Engine {
        var show = MCPRig.show()
        show.presets = [Preset(id: "p-blue", name: "Deep Blue", groupValues: ["washes": ["blue": CueCell(value: 1)]])]
        return try Engine(show: show)
    }

    func testListedAsAWriter() {
        XCTAssertTrue(MCPToolRegistry.toolNames.contains("recall_preset"))
        XCTAssertFalse(MCPToolRegistry.readOnlyNames.contains("recall_preset"))
        XCTAssertEqual(MCPToolRegistry.tools.first { $0.name == "recall_preset" }?.inputSchema()["required"] as? [String], ["preset"])
    }

    func testRecallThroughTheRegistry() throws {
        let e = try engine()
        XCTAssertEqual(MCPToolRegistry.call(e, name: "recall_preset", args: ["preset": "deep blue"]), .ok("Recalled Deep Blue on 2 attribute(s)"))
        XCTAssertEqual(MCPRig.level(e, "w2", "blue"), 1)
    }

    func testBlockedInReadOnlyMode() throws {
        let e = try engine()
        XCTAssertEqual(MCPToolRegistry.call(e, name: "recall_preset", args: ["preset": "p-blue"], readOnly: true), .fail("recall_preset is disabled in read-only mode"))
        XCTAssertNil(MCPRig.level(e, "w1", "blue"))
    }
}
