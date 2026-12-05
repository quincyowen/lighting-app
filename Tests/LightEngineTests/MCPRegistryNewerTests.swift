import XCTest
@testable import LightEngine

final class MCPRegistryNewerTests: XCTestCase {
    func testNewerToolsAreListed() {
        let names = MCPToolRegistry.toolNames
        XCTAssertTrue(names.contains("suggest_energies"))
        XCTAssertTrue(names.contains("get_dmx"))
        XCTAssertTrue(names.contains("set_color_temperature"))
        XCTAssertTrue(MCPToolRegistry.readOnlyNames.isSuperset(of: ["suggest_energies", "get_dmx"]))
        XCTAssertFalse(MCPToolRegistry.readOnlyNames.contains("set_color_temperature"))
    }

    func testDispatchThroughTheRegistry() throws {
        let e = try MCPRig.engine()
        e.time = 0
        e.trySetProgrammer(fixture: "w1", attribute: "dimmer", value: 1)
        e.setProgrammerEnabled(true)
        e.tick()
        XCTAssertEqual(MCPToolRegistry.call(e, name: "get_dmx", args: ["start": 1, "count": 3], readOnly: true), .ok("U1 1-3: 255 0 0"))
        XCTAssertEqual(MCPToolRegistry.call(e, name: "get_dmx", args: ["start": 1, "count": 3]), MCPGetDMXTool.call(e, ["start": 1, "count": 3]))
        let energies = MCPToolRegistry.call(e, name: "suggest_energies", args: ["sections": ["Verse", "Chorus"]], readOnly: true)
        XCTAssertEqual(energies, MCPSuggestEnergiesTool.call(e, ["sections": ["Verse", "Chorus"]]))
        XCTAssertFalse(energies.isError)
    }

    func testColorTemperatureChangesTheProgrammerButNotInReadOnly() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPToolRegistry.call(e, name: "set_color_temperature", args: ["targets": ["w1"], "kelvin": 3200], readOnly: true),
                       .fail("set_color_temperature is disabled in read-only mode"))
        XCTAssertNil(MCPRig.level(e, "w1", "red"))
        let r = MCPToolRegistry.call(e, name: "set_color_temperature", args: ["targets": ["w1"], "kelvin": 3200])
        XCTAssertFalse(r.isError, r.text)
        XCTAssertNotNil(MCPRig.level(e, "w1", "red"))
    }

    func testReadOnlyServerListsTheReaders() throws {
        let e = try MCPRig.engine()
        let locked = MCPToolRegistry.server(engine: e, readOnly: true)
        let short = MCPRig.object(locked.handle(#"{"jsonrpc":"2.0","id":1,"method":"tools/list"}"#)!)
        let names = ((short["result"] as? [String: Any])?["tools"] as? [[String: Any]])?.compactMap { $0["name"] as? String } ?? []
        XCTAssertTrue(names.contains("get_dmx"))
        XCTAssertFalse(names.contains("set_color_temperature"))
    }
}
