import Foundation

public enum MCPEnergyTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "set_energy",
        description: "Scale the look on fixtures or groups by song energy 0...1: brighter, faster effects, bigger movement and faster gobo spin as energy rises.",
        fields: [
            ArgSchema.Field(name: "energy", kind: .number, required: true, minimum: 0, maximum: 1),
            ArgSchema.Field(name: "targets", kind: .array, required: true)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        // Validate arguments
        let validationError = spec.validate(args)
        if let error = validationError {
            return .fail(error)
        }
        
        // Extract energy value
        guard let energy = MCPArgs.number(args, "energy") else {
            return .fail("missing energy")
        }
        
        // Extract targets
        let ids = engine.applyEnergy(energy, targets: MCPArgs.strings(args, "targets"))
        
        // Check if any fixtures were touched
        if ids.isEmpty {
            let targets = MCPArgs.strings(args, "targets")
            return .fail("No dimmer or gobo spin on: " + targets.joined(separator: ", "))
        }
        
        // Create result string
        let l = EnergyScale.levels(energy)
        let result = String(format: "Energy %.2f: intensity %d%%, speed %.2f Hz, movement %.2f, gobo spin %.2f on ",
                            energy,
                            Int((l.intensity * 100).rounded()),
                            l.effectSpeedHz,
                            l.movementSize,
                            l.goboSpin) + ids.joined(separator: ", ")
        
        return .ok(result)
    }
}