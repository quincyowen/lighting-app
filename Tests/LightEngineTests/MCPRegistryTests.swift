import XCTest
@testable import LightEngine

final class MCPRegistryTests: XCTestCase {
    func testToolListAndDispatch() throws {
        XCTAssertEqual(MCPToolRegistry.tools.map { $0.name }, MCPToolRegistry.toolNames)
        XCTAssertEqual(MCPToolRegistry.toolNames.count, 13)
        XCTAssertEqual(Set(MCPToolRegistry.toolNames).count, 13)
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPToolRegistry.call(e, name: "set_haze", args: ["percent": 5]), .ok("Haze 5% (fan 25%) on hz"))
        XCTAssertEqual(MCPToolRegistry.call(e, name: "list_rig", args: [:]).isError, false)
        XCTAssertEqual(MCPToolRegistry.call(e, name: "dance", args: [:]), .fail("Unknown tool: dance"))
        XCTAssertEqual(MCPToolRegistry.call(e, name: "set_color", args: ["targets": ["w1"]]), .fail("missing hex"))
    }

    func testReadOnlyAndServer() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPToolRegistry.call(e, name: "set_color", args: ["targets": ["w1"], "hex": "#fff"], readOnly: true), .fail("set_color is disabled in read-only mode"))
        XCTAssertFalse(MCPToolRegistry.call(e, name: "get_state", args: [:], readOnly: true).isError)
        let open = MCPToolRegistry.server(engine: e)
        let list = MCPRig.object(open.handle(#"{"jsonrpc":"2.0","id":1,"method":"tools/list"}"#)!)
        XCTAssertEqual(((list["result"] as? [String: Any])?["tools"] as? [[String: Any]])?.count, 13)
        let locked = MCPToolRegistry.server(engine: e, readOnly: true)
        let short = MCPRig.object(locked.handle(#"{"jsonrpc":"2.0","id":1,"method":"tools/list"}"#)!)
        XCTAssertEqual(((short["result"] as? [String: Any])?["tools"] as? [[String: Any]])?.map { $0["name"] as? String }, ["build_song_cues", "capture_cue", "get_state", "list_rig"])
        let call = MCPRig.object(open.handle(#"{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"programmer","arguments":{"action":"blackout_on"}}}"#)!)
        XCTAssertEqual((((call["result"] as? [String: Any])?["content"] as? [[String: Any]])?.first)?["text"] as? String, "Blackout on")
        XCTAssertTrue(e.blackout)
    }
}
