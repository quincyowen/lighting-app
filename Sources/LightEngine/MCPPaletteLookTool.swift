import Foundation

public enum MCPPaletteLookTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "palette_look",
        description: "Turn a slide or background color palette (list of hex colors) into a look: colors alternate or run in blocks across the target fixtures.",
        fields: [
            ArgSchema.Field(name: "colors", kind: .array, required: true),
            ArgSchema.Field(name: "targets", kind: .array, required: true),
            ArgSchema.Field(name: "mode", kind: .string, required: false, allowed: ["alternate", "blocks"])
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        let validationResult = spec.validate(args)
        if let error = validationResult {
            return .fail(error)
        }
        
        let hexes = MCPArgs.strings(args, "colors")
        let palette = PaletteLook.colors(hexes)
        
        if palette.isEmpty {
            return .fail("No valid hex colors")
        }
        
        let targets = MCPArgs.strings(args, "targets")
        let mode = MCPArgs.string(args, "mode") ?? "alternate"
        let pairs = engine.applyPalette(hexes, targets: targets, mode: mode)
        
        if pairs.isEmpty {
            return .fail("No color fixtures in the targets")
        }
        
        return .ok("Palette look on \(pairs.count) fixtures: " + pairs.joined(separator: ", "))
    }
}