import Foundation

public enum MCPSetColorTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "set_color",
        description: "Set an RGB color (hex like #FF8800) on fixtures or groups by ID.",
        fields: [
            ArgSchema.Field(name: "targets", kind: .array, required: true),
            ArgSchema.Field(name: "hex", kind: .string, required: true)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        if let message = spec.validate(args) {
            return .fail(message)
        }
        
        let hex = MCPArgs.string(args, "hex")!
        let targets = MCPArgs.strings(args, "targets")
        
        do {
            let result = try engine.setColor(targets: targets, hex: hex)
            
            if result.isEmpty {
                return .fail("No color channels on: " + targets.joined(separator: ", "))
            }
            
            let rgb = HexColorParse.parse(hex)!
            let n = result.count
            let fixtureText = n == 1 ? "fixture" : "fixtures"
            return .ok("Set \(HexColorParse.hex(rgb)) on \(n) \(fixtureText): " + result.joined(separator: ", "))
        } catch {
            return .fail(String(describing: error))
        }
    }
}