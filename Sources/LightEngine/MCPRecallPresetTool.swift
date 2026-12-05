import Foundation

public enum MCPRecallPresetTool {
    public static let spec = MCPToolSpec(name: "recall_preset", description: "Recall a saved preset into the programmer by its id or name (case-insensitive).", fields: [
        ArgSchema.Field(name: "preset", kind: .string, required: true),
    ])
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        if let message = spec.validate(args) { return .fail(message) }
        
        let key = MCPArgs.string(args, "preset")?.trimmingCharacters(in: .whitespaces) ?? ""
        if key.isEmpty { return .fail("Name a preset") }
        
        // Find the preset by ID first, then by name if not found
        let preset = engine.show.presets.first { $0.id == key } ??
            engine.show.presets.first { $0.name.lowercased() == key.lowercased() }
        
        guard let preset = preset else {
            return .fail("No preset named \(key)")
        }
        
        let count = engine.presetValues(preset.id).count
        do {
            try engine.recallPreset(preset.id)
        } catch {
            return .fail("\(error)")
        }
        
        return .ok("Recalled \(preset.name) on \(count) attribute(s)")
    }
}