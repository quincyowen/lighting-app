import Foundation

public enum MCPListPresetsTool {
    public static let spec = MCPToolSpec(
        name: "list_presets",
        description: "List saved presets by id and name, with how many groups or fixtures each one sets. Optional match filters by part of the id or name.",
        fields: [
            ArgSchema.Field(name: "match", kind: .string),
        ]
    )

    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        if let message = spec.validate(args) { return .fail(message) }
        let match = MCPArgs.string(args, "match")?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        let presets = engine.show.presets.filter { preset in
            match.isEmpty
                || preset.id.lowercased().contains(match)
                || preset.name.lowercased().contains(match)
        }
        if presets.isEmpty { return .ok("No presets") }
        let lines = presets.map { preset -> String in
            var line = "\(preset.id): \(preset.name)"
            if !preset.groupValues.isEmpty { line += ", \(preset.groupValues.count) group(s)" }
            if !preset.fixtureValues.isEmpty { line += ", \(preset.fixtureValues.count) fixture(s)" }
            if let folder = preset.folder, !folder.isEmpty { line += ", in \(folder)" }
            if preset.live { line += ", live" }
            return line
        }
        return .ok(lines.joined(separator: "\n"))
    }
}
