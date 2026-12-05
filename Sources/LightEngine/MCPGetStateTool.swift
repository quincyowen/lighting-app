import Foundation

public enum MCPGetStateTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "get_state",
        description: "Read the console state: grand master, blackout, page, BPM, programmer values and every playback (active, fader, cue).",
        fields: []
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        // Validate arguments - should be empty
        if let error = spec.validate(args) {
            return .fail(error)
        }
        
        // Build the state object
        var state: [String: Any] = [
            "grandMaster": engine.grandMaster,
            "blackout": engine.blackout,
            "bpm": engine.tapBPM,
            "programmerEnabled": engine.programmerEnabled,
            "programmer": engine.programmerSnapshot()
        ]
        
        // Handle page (could be nil)
        if let page = engine.currentPage {
            state["page"] = page
        } else {
            state["page"] = NSNull()
        }
        
        // Build playbacks array
        var playbacks: [[String: Any]] = []
        if let snapshots = engine.stream.latest?.playbacks {
            for snapshot in snapshots {
                playbacks.append([
                    "id": snapshot.id,
                    "name": snapshot.name,
                    "active": snapshot.active && !snapshot.releasing,
                    "fader": snapshot.fader,
                    "cue": snapshot.cueName ?? ""
                ])
            }
        }
        
        state["playbacks"] = playbacks
        
        return .ok(MCPArgs.json(state))
    }
}