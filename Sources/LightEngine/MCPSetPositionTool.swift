import Foundation

public enum MCPSetPositionTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "set_position",
        description: "Set pan and/or tilt 0...1 on fixtures or groups. spread fans pan across them (-1...1).",
        fields: [
            ArgSchema.Field(name: "targets", kind: .array, required: true),
            ArgSchema.Field(name: "pan", kind: .number, required: false, minimum: 0, maximum: 1),
            ArgSchema.Field(name: "tilt", kind: .number, required: false, minimum: 0, maximum: 1),
            ArgSchema.Field(name: "spread", kind: .number, required: false, minimum: -1, maximum: 1)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        let validation = spec.validate(args)
        if let error = validation {
            return .fail(error)
        }
        
        let pan = MCPArgs.number(args, "pan")
        let tilt = MCPArgs.number(args, "tilt")
        let spread = MCPArgs.number(args, "spread") ?? 0
        
        if pan == nil && tilt == nil {
            return .fail("Give pan or tilt")
        }
        
        let targets = MCPArgs.strings(args, "targets")
        let ids = engine.setPosition(targets: targets, pan: pan, tilt: tilt, spread: spread)
        
        if ids.isEmpty {
            return .fail("No pan/tilt on: " + targets.joined(separator: ", "))
        }
        
        return .ok("Position set on " + ids.joined(separator: ", "))
    }
}