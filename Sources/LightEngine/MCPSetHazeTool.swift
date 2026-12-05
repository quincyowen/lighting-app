import Foundation

public enum MCPSetHazeTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "set_haze",
        description: "Set haze output in percent (0-100) on every hazer in the rig. Fan follows the output (at least 25%) unless fan_percent is given.",
        fields: [
            ArgSchema.Field(
                name: "percent",
                kind: .number,
                required: true,
                minimum: 0,
                maximum: 100,
                allowed: nil
            ),
            ArgSchema.Field(
                name: "fan_percent",
                kind: .number,
                required: false,
                minimum: 0,
                maximum: 100,
                allowed: nil
            )
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        let validationError = spec.validate(args)
        if let error = validationError {
            return .fail(error)
        }
        
        let percent = MCPArgs.number(args, "percent")!
        let level = percent / 100
        let fan = MCPArgs.number(args, "fan_percent").map { $0 / 100 }
        
        let ids = engine.setHaze(level: level, fan: fan)
        
        if ids.isEmpty {
            return .fail("No haze fixtures in the rig")
        }
        
        let fanValue = fan != nil ? fan! : (level > 0 ? max(level, 0.25) : 0)
        let fanShown = Int((fanValue * 100).rounded())
        let p = Int(percent.rounded())
        
        return .ok("Haze \(p)% (fan \(fanShown)%) on " + ids.joined(separator: ", "))
    }
}