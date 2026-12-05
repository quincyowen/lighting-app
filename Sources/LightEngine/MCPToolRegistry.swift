import Foundation

/// The lighting tools the MCP server offers, in one table.
public enum MCPToolRegistry {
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
        (MCPRecallPresetTool.spec, false, MCPRecallPresetTool.call),
    ]

    public static var toolNames: [String] { entries.map { $0.spec.name } }
    public static var readOnlyNames: Set<String> { Set(entries.filter { $0.readOnly }.map { $0.spec.name }) }
    public static var tools: [MCPToolSpec] { entries.map { $0.spec } }

    public static func call(_ engine: Engine, name: String, args: [String: Any], readOnly: Bool = false) -> MCPToolResult {
        guard let entry = entries.first(where: { $0.spec.name == name }) else { return .fail("Unknown tool: \(name)") }
        if readOnly && !entry.readOnly { return .fail("\(name) is disabled in read-only mode") }
        return entry.run(engine, args)
    }

    public static func server(engine: Engine, readOnly: Bool = false) -> MCPServer {
        let list = readOnly ? entries.filter { $0.readOnly }.map { $0.spec } : tools
        return MCPServer(name: "lighting", version: "0.1", tools: list) { name, args in
            call(engine, name: name, args: args, readOnly: readOnly)
        }
    }
}
