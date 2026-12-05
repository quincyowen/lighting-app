import Foundation

public enum MCPSetIntensityTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "set_intensity",
        description: "Set dimmer level 0...1 on fixtures or groups by ID.",
        fields: [
            .init(name: "targets", kind: .array, required: true),
            .init(name: "level", kind: .number, required: true, minimum: 0, maximum: 1)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        let validation = spec.validate(args)
        if let error = validation {
            return .fail(error)
        }
        
        let targets = MCPArgs.strings(args, "targets") ?? []
        let level = MCPArgs.number(args, "level")
        
        guard let level = level else {
            return .fail("level must be <= 1")
        }
        
        let ids = engine.setIntensity(targets: targets, level: level)
        
        if ids.isEmpty {
            return .fail("No dimmer on: " + targets.joined(separator: ", "))
        }
        
        let percentage = Int((level * 100).rounded())
        let fixtureText = ids.count == 1 ? "fixture" : "fixtures"
        return .ok("Intensity \(percentage)% on \(ids.count) \(fixtureText): " + ids.joined(separator: ", "))
    }
}