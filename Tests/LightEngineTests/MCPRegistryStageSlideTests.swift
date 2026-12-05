import XCTest
@testable import LightEngine

final class MCPRegistryStageSlideTests: XCTestCase {
    func testBothToolsAreListedAsReaders() {
        XCTAssertTrue(MCPToolRegistry.toolNames.contains("get_stage"))
        XCTAssertTrue(MCPToolRegistry.toolNames.contains("cue_from_slide"))
        XCTAssertTrue(MCPToolRegistry.readOnlyNames.isSuperset(of: ["get_stage", "cue_from_slide"]))
    }

    func testGetStageThroughTheRegistry() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPToolRegistry.call(e, name: "get_stage", args: [:], readOnly: true), .fail("Nothing rendered yet"))
        e.time = 0
        e.trySetProgrammer(fixture: "w1", attribute: "dimmer", value: 1)
        e.setProgrammerEnabled(true)
        e.tick()
        let viaRegistry = MCPToolRegistry.call(e, name: "get_stage", args: ["match": "w1"], readOnly: true)
        XCTAssertEqual(viaRegistry, MCPGetStageTool.call(e, ["match": "w1"]))
        XCTAssertTrue(viaRegistry.text.contains("dimmer 100%"), viaRegistry.text)
    }

    func testCueFromSlideThroughTheRegistry() throws {
        let e = try MCPRig.engine()
        let args: [String: Any] = ["label": "Chorus", "targets": ["washes"], "palette": ["#00ff00"]]
        let r = MCPToolRegistry.call(e, name: "cue_from_slide", args: args, readOnly: true)
        XCTAssertFalse(r.isError, r.text)
        XCTAssertEqual(r, MCPCueFromSlideTool.call(e, args))
        XCTAssertEqual(try JSONDecoder().decode([Cue].self, from: Data(r.text.utf8)).count, 1)
    }
}
