import Foundation

public enum MCPListPresetsTool {
    public static let spec = MCPToolSpec(name: "list_presets", description: "List the palette presets in the show: id, name, how many fixture attributes each one sets, and whether it is live or in a folder. Optional match filters by part of an id or name.", fields: [
        ArgSchema.Field(name: "match", kind: .string),
    ])
    
    public static func line(_ preset: Preset, attributes: Int) -> String {
        var result = "\(preset.id) \(preset.name): \(attributes) attribute(s)"
        if preset.live {
            result += ", live"
        }
        if let folder = preset.folder, !folder.isEmpty {
            result += ", folder \(folder)"
        }
        return result
    }
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        if let message = spec.validate(args) { return .fail(message) }
        
        let m = (MCPArgs.string(args, "match") ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        if engine.show.presets.isEmpty {
            return .ok("No presets in this show")
        }
        
        let rows = engine.show.presets.filter { preset in
            m.isEmpty || preset.id.lowercased().contains(m) || preset.name.lowercased().contains(m)
        }
        
        if rows.isEmpty {
            return .ok("No presets match")
        }
        
        let lines = rows.map { line($0, attributes: engine.presetValues($0.id).count) }
        return .ok(lines.joined(separator: "\n"))
    }
}