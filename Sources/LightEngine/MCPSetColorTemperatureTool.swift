import Foundation

public enum MCPSetColorTemperatureTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "set_color_temperature",
        description: "Set a white color temperature in Kelvin (1500 warm candle/tungsten ... 12000 cool blue sky) on fixtures or groups.",
        fields: [
            ArgSchema.Field(name: "targets", kind: .array, required: true),
            ArgSchema.Field(name: "kelvin", kind: .number, required: true, minimum: 1500, maximum: 12000)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        let validation = spec.validate(args)
        if let error = validation {
            return .fail(error)
        }
        
        let kelvin = MCPArgs.number(args, "kelvin")!
        let rgb = ColorTemperatureRGB.rgb(kelvin: kelvin)
        let hex = HexColorParse.hex(rgb)
        
        do {
            let ids = try engine.setColor(targets: MCPArgs.strings(args, "targets"), hex: hex)
            if ids.isEmpty {
                return .fail("No color channels on: " + MCPArgs.strings(args, "targets").joined(separator: ", "))
            }
            
            let n = ids.count
            return .ok("Set \(Int(kelvin.rounded())) K (\(hex)) on \(n) fixture(s): " + ids.joined(separator: ", "))
        } catch {
            return .fail(String(describing: error))
        }
    }
}