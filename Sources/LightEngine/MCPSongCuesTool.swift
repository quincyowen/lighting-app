import Foundation

public enum MCPSongCuesTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "build_song_cues",
        description: "Build one named cue per song section (intro, verse, chorus, bridge) from the current programmer look, scaled by each section's energy. energies is a fraction 0...1 or a mark 2...10 per section (8 is a chorus). Returns the cues as JSON.",
        fields: [
            ArgSchema.Field(name: "song", kind: .string, required: true),
            ArgSchema.Field(name: "sections", kind: .array, required: true),
            ArgSchema.Field(name: "energies", kind: .array),
            ArgSchema.Field(name: "fade", kind: .number, minimum: 0, maximum: 30)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        let validationResult = spec.validate(args)
        if let error = validationResult {
            return .fail(error)
        }
        
        let sections = MCPArgs.strings(args, "sections")
        if sections.isEmpty {
            return .fail("No sections")
        }
        
        let look = engine.programmerSnapshot()
        if look.isEmpty {
            return .fail("Set a look first (the programmer is empty)")
        }
        
        let energies = MCPArgs.numbers(args, "energies").map(EnergyScale.unit)
        let fade = MCPArgs.number(args, "fade") ?? 2
        
        let cues = SongCues.build(song: MCPArgs.string(args, "song") ?? "", sections: sections, look: look, energies: energies, fade: fade)
        
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys]
            let data = try encoder.encode(cues)
            return .ok(String(data: data, encoding: .utf8) ?? "")
        } catch {
            return .fail("Could not encode cues")
        }
    }
}