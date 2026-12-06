import Foundation

/// The lighting tools the MCP server offers, in one table.
public enum MCPToolRegistry {
    /// Told to the client during initialize.
    public static let instructions = "Drive the live lighting show. list_rig, list_presets, list_cues, get_stage, get_state, and get_dmx are read-only. set_color, set_gobo, and set_position take fixture or group ids. set_haze is a percent. build_song_cues and build_song_look name one cue per section (intro, verse, chorus, bridge). set_energy takes a fraction 0...1 or a song-energy mark 2...10 (8 is a chorus). import_cues writes the cues into the show file. import_lightkey converts a Lightkey project into a new show file."

    /// The show file `lightctl mcp` was started with; import_cues writes into it. nil when there is none.
    public static var showPath: String?

    private typealias Entry = (spec: MCPToolSpec, readOnly: Bool, run: (Engine, [String: Any]) -> MCPToolResult)

    private static let entries: [Entry] = [
        (MCPSetColorTool.spec, false, MCPSetColorTool.call),
        (MCPSetIntensityTool.spec, false, MCPSetIntensityTool.call),
        (MCPSetGoboTool.spec, false, MCPSetGoboTool.call),
        (MCPSetPositionTool.spec, false, MCPSetPositionTool.call),
        (MCPSetHazeTool.spec, false, MCPSetHazeTool.call),
        (MCPPaletteLookTool.spec, false, MCPPaletteLookTool.call),
        (MCPEnergyTool.spec, false, MCPEnergyTool.call),
        (MCPSongCuesTool.spec, true, MCPSongCuesTool.call),
        (MCPCaptureCueTool.spec, true, MCPCaptureCueTool.call),
        (MCPGetStateTool.spec, true, MCPGetStateTool.call),
        (MCPPlaybackTool.spec, false, MCPPlaybackTool.call),
        (MCPListRigTool.spec, true, MCPListRigTool.call),
        (MCPListPresetsTool.spec, true, MCPListPresetsTool.call),
        (MCPRecallPresetTool.spec, false, MCPRecallPresetTool.call),
        (MCPProgrammerTool.spec, false, MCPProgrammerTool.call),
        (MCPImportCuesTool.spec, false, { _, args in
            guard let path = MCPToolRegistry.showPath else { return .fail("No show file: start lightctl mcp with a show file path") }
            return MCPImportCuesTool.call(showPath: path, args)
        }),
        (MCPSongLookTool.spec, true, MCPSongLookTool.call),
        (MCPRunEffectTool.spec, false, MCPRunEffectTool.call),
        (MCPListCuesTool.spec, true, MCPListCuesTool.call),
        (MCPSuggestEnergiesTool.spec, true, MCPSuggestEnergiesTool.call),
        (MCPGetDMXTool.spec, true, MCPGetDMXTool.call),
        (MCPSetColorTemperatureTool.spec, false, MCPSetColorTemperatureTool.call),
        (MCPGetStageTool.spec, true, MCPGetStageTool.call),
        (MCPCueFromSlideTool.spec, true, MCPCueFromSlideTool.call),
        (MCPImportLightkeyTool.spec, false, { _, args in MCPImportLightkeyTool.call(args) }),
    ]

    public static var toolNames: [String] { entries.map { $0.spec.name } }
    public static var readOnlyNames: Set<String> { Set(entries.filter { $0.readOnly }.map { $0.spec.name }) }
    public static var tools: [MCPToolSpec] { entries.map { $0.spec } }

    /// Tool specs for tools/list, with read-only marks filled in. `readOnly` keeps only the readers.
    public static func listedTools(readOnly: Bool) -> [MCPToolSpec] {
        entries.compactMap { entry in
            if readOnly && !entry.readOnly { return nil }
            var spec = entry.spec
            spec.readOnly = entry.readOnly
            return spec
        }
    }

    public static func call(_ engine: Engine, name: String, args: [String: Any], readOnly: Bool = false) -> MCPToolResult {
        guard let entry = entries.first(where: { $0.spec.name == name }) else { return .fail("Unknown tool: \(name)") }
        if readOnly && !entry.readOnly { return .fail("\(name) is disabled in read-only mode") }
        return entry.run(engine, args)
    }

    /// `lock` serializes tool calls with the host's tick when stdio and HTTP share one engine.
    public static func server(engine: Engine, readOnly: Bool = false, lock: NSLock? = nil) -> MCPServer {
        MCPServer(name: "lighting", version: "0.1", tools: listedTools(readOnly: readOnly), instructions: instructions) { name, args in
            lock?.lock()
            defer { lock?.unlock() }
            return call(engine, name: name, args: args, readOnly: readOnly)
        }
    }
}
