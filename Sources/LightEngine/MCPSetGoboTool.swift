import Foundation

public enum MCPSetGoboTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "set_gobo",
        description: "Select a gobo (slot 0...1 of the gobo wheel channel) and/or set gobo spin 0...1 on fixtures or groups.",
        fields: [
            ArgSchema.Field(name: "targets", kind: .array, required: true),
            ArgSchema.Field(name: "slot", kind: .number, required: false, minimum: 0, maximum: 1),
            ArgSchema.Field(name: "spin", kind: .number, required: false, minimum: 0, maximum: 1)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult
    {
        let validation = spec.validate(args)
        if let validation = validation {
            return .fail(validation)
        }
        
        let slot = MCPArgs.number(args, "slot")
        let spin = MCPArgs.number(args, "spin")
        
        if slot == nil && spin == nil {
            return .fail("Give slot or spin")
        }
        
        let targets = MCPArgs.strings(args, "targets") ?? []
        let ids = engine.setGobo(targets: targets, slot: slot, spin: spin)
        
        if ids.isEmpty {
            return .fail("No gobo channels on: " + targets.joined(separator: ", "))
        }
        
        var parts: [String] = []
        if let slot = slot {
            parts.append("slot \(String(format: "%.2f", slot))")
        }
        if let spin = spin {
            parts.append("spin \(String(format: "%.2f", spin))")
        }
        
        return .ok("Gobo \(parts.joined(separator: ", ")) on " + ids.joined(separator: ", "))
    }
}