import Foundation

public enum MCPGetDMXTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "get_dmx",
        description: "Read the DMX values the console is outputting right now: universe (default 1), first address (default 1) and how many channels (default 16, at most 64).",
        fields: [
            ArgSchema.Field(name: "universe", kind: .number, required: false, minimum: 1, maximum: 64),
            ArgSchema.Field(name: "start", kind: .number, required: false, minimum: 1, maximum: 512),
            ArgSchema.Field(name: "count", kind: .number, required: false, minimum: 1, maximum: 64)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        let validationResult = spec.validate(args)
        if let error = validationResult {
            return .fail(error)
        }
        
        let universe = Int(MCPArgs.number(args, "universe") ?? 1)
        let start = Int(MCPArgs.number(args, "start") ?? 1)
        let count = Int(MCPArgs.number(args, "count") ?? 16)
        
        let values = engine.dmxRange(universe: universe, start: start, count: count)
        
        if values.isEmpty {
            return .fail("Address out of range")
        }
        
        let startStr = String(start)
        let endStr = String(start + values.count - 1)
        let valuesStr = values.map { String($0) }.joined(separator: " ")
        
        return .ok("U\(universe) \(startStr)-\(endStr): \(valuesStr)")
    }
}