import Foundation

public enum MCPEnergyTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "set_energy",
        description: "Scale the look on fixtures or groups by song energy: brighter, faster effects, bigger movement and faster gobo spin as energy rises. Pass a fraction 0...1, or a mark 2...10 (divided by 10, so 8 is a chorus). 0 is the quiet floor. 1 and 10 are both full.",
        fields: [
            ArgSchema.Field(name: "energy", kind: .number, required: true, minimum: 0, maximum: 10),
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
        let unit = EnergyScale.unit(energy)
        let ids = engine.applyEnergy(unit, targets: MCPArgs.strings(args, "targets"))
        
        // Check if any fixtures were touched
        if ids.isEmpty {
            let targets = MCPArgs.strings(args, "targets")
            return .fail("No dimmer or gobo spin on: " + targets.joined(separator: ", "))
        }
        
        // Create result string. Fractions stay "Energy 0.80" so a 0...1 caller sees the value it sent.
        let l = EnergyScale.levels(unit)
        let head = energy > 1 ? String(format: "Energy %.0f/10", energy) : String(format: "Energy %.2f", unit)
        let result = String(format: "%@: intensity %d%%, speed %.2f Hz, movement %.2f, gobo spin %.2f on ",
                            head,
                            Int((l.intensity * 100).rounded()),
                            l.effectSpeedHz,
                            l.movementSize,
                            l.goboSpin) + ids.joined(separator: ", ")
        
        return .ok(result)
    }
}