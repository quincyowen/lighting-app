import Foundation

public enum MCPSetIntensityTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "set_intensity",
        description: "Set dimmer level on fixtures or groups by ID. Give level (0...1) or level_text such as \"50%\", \"full\" or \"off\".",
        fields: [
            ArgSchema.Field(name: "targets", kind: .array, required: true),
            ArgSchema.Field(name: "level", kind: .number, required: false, minimum: 0, maximum: 1),
            ArgSchema.Field(name: "level_text", kind: .string, required: false)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        if let message = spec.validate(args) {
            return .fail(message)
        }
        
        let targets = MCPArgs.strings(args, "targets")
        
        let level: Double
        if let levelNumber = MCPArgs.number(args, "level") {
            level = levelNumber
        } else if let text = MCPArgs.string(args, "level_text") {
            guard let parsedLevel = MCPLevelArg.parse(text) else {
                return .fail("Not a level: \(text)")
            }
            level = parsedLevel
        } else {
            return .fail("missing level")
        }
        
        let ids = engine.setIntensity(targets: targets, level: level)
        if ids.isEmpty {
            return .fail("No dimmer on: " + targets.joined(separator: ", "))
        }
        
        return .ok("Intensity \(Int((level * 100).rounded()))% on \(ids.count) \(ids.count == 1 ? "fixture" : "fixtures"): " + ids.joined(separator: ", "))
    }
}