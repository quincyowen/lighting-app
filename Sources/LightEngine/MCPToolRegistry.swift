import Foundation

public enum MCPToolRegistry {
    public static let toolNames: [String] = [
        "set_color",
        "set_intensity",
        "set_gobo",
        "set_position",
        "set_haze",
        "palette_look",
        "set_energy",
        "build_song_cues",
        "capture_cue",
        "get_state",
        "playback",
        "list_rig",
        "programmer"
    ]
    
    public static let readOnlyNames: Set<String> = [
        "get_state",
        "list_rig",
        "build_song_cues",
        "capture_cue"
    ]
    
    public static var tools: [MCPToolSpec] {
        let toolSpecs: [(MCPToolSpec, (Engine, [String: Any]) -> MCPToolResult)] = [
            (MCPSetColorTool.spec, MCPSetColorTool.call),
            (MCPSetIntensityTool.spec, MCPSetIntensityTool.call),
            (MCPSetGoboTool.spec, MCPSetGoboTool.call),
            (MCPSetPositionTool.spec, MCPSetPositionTool.call),
            (MCPSetHazeTool.spec, MCPSetHazeTool.call),
            (MCPPaletteLookTool.spec, MCPPaletteLookTool.call),
            (MCPEnergyTool.spec, MCPEnergyTool.call),
            (MCPSongCuesTool.spec, MCPSongCuesTool.call),
            (MCPCaptureCueTool.spec, MCPCaptureCueTool.call),
            (MCPGetStateTool.spec, MCPGetStateTool.call),
            (MCPPlaybackTool.spec, MCPPlaybackTool.call),
            (MCPListRigTool.spec, MCPListRigTool.call),
            (MCPProgrammerTool.spec, MCPProgrammerTool.call)
        ]
        
        return toolSpecs.map { $0.0 }
    }
    
    public static func call(_ engine: Engine, name: String, args: [String: Any], readOnly: Bool = false) -> MCPToolResult {
        guard toolNames.contains(name) else {
            return .fail("Unknown tool: \(name)")
        }
        
        if readOnly && !readOnlyNames.contains(name) {
            return .fail("\(name) is disabled in read-only mode")
        }
        
        switch name {
        case "set_color":
            return MCPSetColorTool.call(engine, args)
        case "set_intensity":
            return MCPSetIntensityTool.call(engine, args)
        case "set_gobo":
            return MCPSetGoboTool.call(engine, args)
        case "set_position":
            return MCPSetPositionTool.call(engine, args)
        case "set_haze":
            return MCPSetHazeTool.call(engine, args)
        case "palette_look":
            return MCPPaletteLookTool.call(engine, args)
        case "set_energy":
            return MCPEnergyTool.call(engine, args)
        case "build_song_cues":
            return MCPSongCuesTool.call(engine, args)
        case "capture_cue":
            return MCPCaptureCueTool.call(engine, args)
        case "get_state":
            return MCPGetStateTool.call(engine, args)
        case "playback":
            return MCPPlaybackTool.call(engine, args)
        case "list_rig":
            return MCPListRigTool.call(engine, args)
        case "programmer":
            return MCPProgrammerTool.call(engine, args)
        default:
            return .fail("Unknown tool: \(name)")
        }
    }
    
    public static func server(engine: Engine, readOnly: Bool = false) -> MCPServer {
        let toolsToUse = readOnly ? tools.filter { readOnlyNames.contains($0.name) } : tools
        return MCPServer(
            name: "lighting",
            version: "0.1",
            tools: toolsToUse,
            handler: { name, args in
                call(engine, name: name, args: args, readOnly: readOnly)
            }
        )
    }
}