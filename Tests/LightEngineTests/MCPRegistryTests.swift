import XCTest
@testable import LightEngine

final class MCPRegistryTests: XCTestCase {
    func testToolListAndDispatch() throws {
        XCTAssertEqual(MCPToolRegistry.tools.map { $0.name }, MCPToolRegistry.toolNames)
        XCTAssertEqual(MCPToolRegistry.toolNames.count, 25)
        XCTAssertEqual(Set(MCPToolRegistry.toolNames).count, 25)
        XCTAssertTrue(MCPToolRegistry.toolNames.contains("recall_preset"))
        XCTAssertTrue(MCPToolRegistry.toolNames.contains("list_presets"))
        XCTAssertTrue(MCPToolRegistry.readOnlyNames.contains("list_presets"))
        XCTAssertFalse(MCPToolRegistry.readOnlyNames.contains("recall_preset"))
        XCTAssertEqual(Array(MCPToolRegistry.toolNames.suffix(10)), ["import_cues", "build_song_look", "run_effect", "list_cues", "suggest_energies", "get_dmx", "set_color_temperature", "get_stage", "cue_from_slide", "import_lightkey"])
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPToolRegistry.call(e, name: "set_haze", args: ["percent": 5]), .ok("Haze 5% (fan 25%) on hz"))
        XCTAssertEqual(MCPToolRegistry.call(e, name: "list_rig", args: [:]).isError, false)
        XCTAssertEqual(MCPToolRegistry.call(e, name: "dance", args: [:]), .fail("Unknown tool: dance"))
        XCTAssertEqual(MCPToolRegistry.call(e, name: "set_color", args: ["targets": ["w1"]]), .fail("missing hex"))
    }

    func testNewToolsAreReachable() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPToolRegistry.call(e, name: "list_cues", args: [:]), .ok("c1: Walk In, fade 0.0s, 1 set, in p1\nc2: Worship, fade 0.0s, 1 set, in p2"))
        XCTAssertEqual(MCPToolRegistry.call(e, name: "run_effect", args: ["action": "start", "id": "breathe", "targets": ["washes"], "attribute": "dimmer", "speed_hz": 0.5, "size": 0.3]),
                       .ok("Started effect breathe: sine dimmer at 0.50 Hz, size 0.30 on w1, w2"))
        let look = MCPToolRegistry.call(e, name: "build_song_look", args: ["song": "Grace", "sections": ["Verse", "Chorus"], "palette": ["#ff0000"], "targets": ["w1"]])
        XCTAssertFalse(look.isError)
        XCTAssertEqual(ShowCueImport.decode(look.text).map { $0.name }, ["Grace - Verse", "Grace - Chorus"])
    }

    func testImportCuesNeedsAShowPath() throws {
        let e = try MCPRig.engine()
        MCPToolRegistry.showPath = nil
        XCTAssertEqual(MCPToolRegistry.call(e, name: "import_cues", args: ["cues": "[]"]), .fail("No show file: start lightctl mcp with a show file path"))
        let dir = NSTemporaryDirectory() + "mcp-registry-" + UUID().uuidString
        try FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        let path = dir + "/show.json"
        try JSONEncoder().encode(MCPRig.show()).write(to: URL(fileURLWithPath: path))
        MCPToolRegistry.showPath = path
        defer { MCPToolRegistry.showPath = nil }
        let cues = e.buildSongLook(song: "Grace", sections: ["Verse", "Chorus"], palette: ["#ff0000"], energies: [], targets: ["w1"])
        let json = String(data: try JSONEncoder().encode(cues), encoding: .utf8)!
        let r = MCPToolRegistry.call(e, name: "import_cues", args: ["cues": json])
        XCTAssertTrue(r.text.hasPrefix("Imported 2 cue(s) into playback grace. Backup: "), r.text)
        XCTAssertEqual(try Show.load(from: URL(fileURLWithPath: path)).cues.count, 4)
    }

    func testReadOnlyAndServer() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPToolRegistry.call(e, name: "set_color", args: ["targets": ["w1"], "hex": "#fff"], readOnly: true), .fail("set_color is disabled in read-only mode"))
        XCTAssertEqual(MCPToolRegistry.call(e, name: "run_effect", args: ["action": "stop", "id": "x", "targets": ["w1"]], readOnly: true), .fail("run_effect is disabled in read-only mode"))
        XCTAssertEqual(MCPToolRegistry.call(e, name: "import_cues", args: ["cues": "[]"], readOnly: true), .fail("import_cues is disabled in read-only mode"))
        XCTAssertFalse(MCPToolRegistry.call(e, name: "list_cues", args: [:], readOnly: true).isError)
        let open = MCPToolRegistry.server(engine: e)
        let list = MCPRig.object(open.handle(#"{"jsonrpc":"2.0","id":1,"method":"tools/list"}"#)!)
        let listed = (list["result"] as? [String: Any])?["tools"] as? [[String: Any]] ?? []
        XCTAssertEqual(listed.count, 25)
        let presets = listed.first { $0["name"] as? String == "list_presets" }
        let color = listed.first { $0["name"] as? String == "set_color" }
        XCTAssertEqual((presets?["annotations"] as? [String: Any])?["readOnlyHint"] as? Bool, true)
        XCTAssertEqual((color?["annotations"] as? [String: Any])?["readOnlyHint"] as? Bool, false)
        XCTAssertEqual((color?["annotations"] as? [String: Any])?["destructiveHint"] as? Bool, true)
        let locked = MCPToolRegistry.server(engine: e, readOnly: true)
        let short = MCPRig.object(locked.handle(#"{"jsonrpc":"2.0","id":1,"method":"tools/list"}"#)!)
        XCTAssertEqual(((short["result"] as? [String: Any])?["tools"] as? [[String: Any]])?.map { $0["name"] as? String },
                       ["build_song_cues", "capture_cue", "get_state", "list_rig", "list_presets", "build_song_look", "list_cues", "suggest_energies", "get_dmx", "get_stage", "cue_from_slide"])
        XCTAssertEqual(MCPToolRegistry.call(e, name: "recall_preset", args: ["preset": "x"], readOnly: true), .fail("recall_preset is disabled in read-only mode"))
        XCTAssertEqual(MCPToolRegistry.call(e, name: "list_presets", args: [:], readOnly: true), .ok("No presets"))
        let call = MCPRig.object(open.handle(#"{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"programmer","arguments":{"action":"blackout_on"}}}"#)!)
        XCTAssertEqual((((call["result"] as? [String: Any])?["content"] as? [[String: Any]])?.first)?["text"] as? String, "Blackout on")
        XCTAssertTrue(e.blackout)
    }
}
