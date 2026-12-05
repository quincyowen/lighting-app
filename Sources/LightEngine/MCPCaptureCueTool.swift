import Foundation

public enum MCPCaptureCueTool {
    public static let spec = MCPToolSpec(name: "capture_cue", description: "Record the current programmer look as a named cue (optionally only some fixtures or groups). Returns the cue as JSON.", fields: [
        ArgSchema.Field(name: "name", kind: .string, required: true),
        ArgSchema.Field(name: "id", kind: .string),
        ArgSchema.Field(name: "fade", kind: .number, minimum: 0, maximum: 60),
        ArgSchema.Field(name: "targets", kind: .array),
    ])

    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        if let message = spec.validate(args) { return .fail(message) }
        let name = MCPArgs.string(args, "name")!
        let id = MCPArgs.string(args, "id") ?? name.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).joined(separator: "-")
        let cue = engine.captureCue(id: id, name: name, fade: MCPArgs.number(args, "fade") ?? 0, targets: MCPArgs.strings(args, "targets"))
        if cue.fixtureValues.isEmpty { return .fail("The programmer is empty") }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(cue), let text = String(data: data, encoding: .utf8) else { return .fail("Could not encode cue") }
        return .ok(text)
    }
}
