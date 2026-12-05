import Foundation

extension Engine {
    /// Playback ID for an ID, or for a name compared case-insensitively after trimming whitespace. nil when none matches.
    public func playbackID(matching text: String) -> String? {
        let t = text.trimmingCharacters(in: .whitespaces)
        // First check if there's a playback with matching ID
        for playback in show.playbacks {
            if playback.id == t {
                return playback.id
            }
        }
        // Then check if there's a playback with matching name (case insensitive)
        let tLower = t.lowercased()
        for playback in show.playbacks {
            if playback.name.lowercased() == tLower {
                return playback.id
            }
        }
        return nil
    }
}

public enum MCPPlaybackTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "playback",
        description: "Fire a playback by ID or name: go, back, release, or fader (needs level 0...1).",
        fields: [
            ArgSchema.Field(name: "playback", kind: .string, required: true),
            ArgSchema.Field(name: "action", kind: .string, required: true, allowed: ["go", "back", "release", "fader"]),
            ArgSchema.Field(name: "level", kind: .number, required: false, minimum: 0, maximum: 1)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        let playback = args["playback"] as? String ?? ""
        guard let id = engine.playbackID(matching: playback) else {
            return .fail("Unknown playback: \(playback)")
        }
        
        let name = engine.show.playbacks.first { $0.id == id }?.name ?? ""
        
        guard let action = args["action"] as? String else {
            return .fail("action must be one of go, back, release, fader")
        }
        
        switch action {
        case "go":
            do {
                try engine.go(id)
                return .ok("GO \(name)")
            } catch {
                return .fail(String(describing: error))
            }
        case "back":
            do {
                try engine.back(id)
                return .ok("BACK \(name)")
            } catch {
                return .fail(String(describing: error))
            }
        case "release":
            do {
                try engine.release(id)
                return .ok("Released \(name)")
            } catch {
                return .fail(String(describing: error))
            }
        case "fader":
            guard let level = MCPArgs.number(args, "level") else {
                return .fail("fader needs level")
            }
            if level < 0 || level > 1 {
                return .fail("fader level must be between 0 and 1")
            }
            do {
                try engine.setFader(id, level)
                let percentage = Int((level * 100).rounded())
                return .ok("\(name) fader \(percentage)%")
            } catch {
                return .fail(String(describing: error))
            }
        default:
            return .fail("action must be one of go, back, release, fader")
        }
    }
}