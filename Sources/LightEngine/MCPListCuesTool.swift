import Foundation

public enum MCPListCuesTool {
    public static let spec = MCPToolSpec(name: "list_cues", description: "List the cues in the show with their fade time, how many fixtures or groups they set, and which playbacks use them. Optionally filter by part of the name.", fields: [
        ArgSchema.Field(name: "match", kind: .string),
    ])

    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        if let message = spec.validate(args) { return .fail(message) }
        let summaries = engine.cueSummaries(matching: MCPArgs.string(args, "match"))
        if summaries.isEmpty { return .ok("No cues") }
        let lines = summaries.map { s -> String in
            var line = "\(s.id): \(s.name), fade \(String(format: "%.1f", s.fadeIn))s, \(s.fixtureCount) set"
            if !s.playbacks.isEmpty { line += ", in " + s.playbacks.joined(separator: ", ") }
            return line
        }
        return .ok(lines.joined(separator: "\n"))
    }
}
