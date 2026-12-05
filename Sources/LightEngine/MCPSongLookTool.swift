import Foundation

public enum MCPSongLookTool {
    public static let spec = MCPToolSpec(name: "build_song_look", description: "Build one cue per song section (intro, verse, chorus, bridge) from a palette (hex colors from the slide) with no programmer look needed. Each section rotates the colors across the targets and scales dimmer and gobo spin by its energy, a fraction 0...1 or a mark 2...10. Returns the cues as JSON.", fields: [
        ArgSchema.Field(name: "song", kind: .string, required: true),
        ArgSchema.Field(name: "sections", kind: .array, required: true),
        ArgSchema.Field(name: "palette", kind: .array, required: true),
        ArgSchema.Field(name: "targets", kind: .array, required: true),
        ArgSchema.Field(name: "energies", kind: .array),
        ArgSchema.Field(name: "fade", kind: .number, minimum: 0, maximum: 30),
    ])

    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        if let message = spec.validate(args) { return .fail(message) }
        let sections = MCPArgs.strings(args, "sections")
        if sections.isEmpty { return .fail("No sections") }
        let palette = MCPArgs.strings(args, "palette")
        if PaletteLook.colors(palette).isEmpty { return .fail("No valid hex colors in palette") }
        let cues = engine.buildSongLook(song: MCPArgs.string(args, "song") ?? "", sections: sections, palette: palette,
                                        energies: MCPArgs.numbers(args, "energies").map(EnergyScale.unit), targets: MCPArgs.strings(args, "targets"),
                                        fade: MCPArgs.number(args, "fade") ?? 2)
        if cues.isEmpty { return .fail("No fixtures matched the targets") }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(cues), let text = String(data: data, encoding: .utf8) else { return .fail("Could not encode cues") }
        return .ok(text)
    }
}
