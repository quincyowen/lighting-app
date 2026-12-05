import Foundation

public enum MCPRunEffectTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "run_effect",
        description: "Start or stop a repeating effect (sine, square or ramp) on an attribute of fixtures or groups, for example a slow pan sway or a breathing dimmer. Use the same id to stop it. Spread offsets the phase across the fixtures (0...1). Effects ride on what playing cues output; a value held in the programmer is not moved, so clear the programmer first.",
        fields: [
            ArgSchema.Field(name: "action", kind: .string, required: true, allowed: ["start", "stop"]),
            ArgSchema.Field(name: "id", kind: .string, required: true),
            ArgSchema.Field(name: "targets", kind: .array, required: true),
            ArgSchema.Field(name: "attribute", kind: .string, allowed: ["dimmer", "pan", "tilt", "red", "green", "blue"]),
            ArgSchema.Field(name: "waveform", kind: .string, allowed: ["sine", "square", "ramp"]),
            ArgSchema.Field(name: "speed_hz", kind: .number, minimum: 0, maximum: 10),
            ArgSchema.Field(name: "size", kind: .number, minimum: 0, maximum: 1),
            ArgSchema.Field(name: "spread", kind: .number, minimum: 0, maximum: 1)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult
    {
        guard let action = args["action"] as? String else {
            return .fail("Missing action")
        }
        
        guard let id = args["id"] as? String else {
            return .fail("Missing id")
        }
        
        guard let targets = args["targets"] as? [String] else {
            return .fail("Missing targets")
        }
        
        if action == "stop" {
            let ids = engine.stopEffect(id: id, targets: targets)
            if ids.isEmpty {
                return .fail("No fixtures matched the targets")
            }
            return .ok("Stopped effect \(id) on \(ids.joined(separator: ", "))")
        } else if action == "start" {
            guard let attribute = args["attribute"] as? String else {
                return .fail("start needs an attribute")
            }
            
            let waveform = args["waveform"] as? String ?? "sine"
            let speedHz = args["speed_hz"] as? Double ?? 0.25
            let size = args["size"] as? Double ?? 0.2
            let spread = args["spread"] as? Double ?? 0
            
            let ids = engine.startEffect(id: id, targets: targets, attribute: attribute, waveform: Effect.Waveform(rawValue: waveform) ?? .sine, speedHz: speedHz, size: size, spread: spread)
            
            if ids.isEmpty {
                return .fail("No \(attribute) channel on the targets")
            }
            
            let formattedSpeed = String(format: "%.2f", speedHz)
            let formattedSize = String(format: "%.2f", size)
            return .ok("Started effect \(id): \(waveform) \(attribute) at \(formattedSpeed) Hz, size \(formattedSize) on \(ids.joined(separator: ", "))")
        } else {
            return .fail("Invalid action")
        }
    }
}