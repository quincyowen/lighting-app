import Foundation

public enum MCPCueFromSlideTool {
    public static let defaultPalette = ["#FFD8A8"]   // warm white, used when the slide gives no colors
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "cue_from_slide",
        description: "Build one cue for a presentation slide: the slide's group label (Intro, Verse 1, Chorus, Bridge) sets the energy unless energy is given (a fraction 0...1 or a mark 2...10), and hex colors from the slide set the palette (warm white when none). Returns a JSON array with the cue, ready for import_cues.",
        fields: [
            ArgSchema.Field(name: "label", kind: .string, required: true),
            ArgSchema.Field(name: "targets", kind: .array, required: true),
            ArgSchema.Field(name: "palette", kind: .array, required: false),
            ArgSchema.Field(name: "song", kind: .string, required: false),
            ArgSchema.Field(name: "energy", kind: .number, required: false, minimum: 0, maximum: 10),
            ArgSchema.Field(name: "fade", kind: .number, required: false, minimum: 0, maximum: 30)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        // 1. Validate arguments
        if let message = spec.validate(args) {
            return .fail(message)
        }
        
        // 2. Get and validate label
        let label = MCPArgs.string(args, "label")!.trimmingCharacters(in: .whitespaces)
        if label.isEmpty {
            return .fail("No slide label")
        }
        
        // 3. Get palette
        let palette = MCPArgs.strings(args, "palette") ?? []
        let actualPalette = palette.isEmpty ? defaultPalette : palette
        
        // Check if any palette colors are valid hex
        if PaletteLook.colors(actualPalette).isEmpty {
            return .fail("No valid hex colors in palette")
        }
        
        // 4. Get energy
        let energy = EnergyScale.unit(MCPArgs.number(args, "energy") ?? SectionEnergy.guess(label))
        
        // 5. Build cues
        let song = MCPArgs.string(args, "song") ?? ""
        let targets = MCPArgs.strings(args, "targets") ?? []
        let fade = MCPArgs.number(args, "fade") ?? 2
        
        let cues = engine.buildSongLook(
            song: song,
            sections: [label],
            palette: actualPalette,
            energies: [energy],
            targets: targets,
            fade: fade
        )
        
        // 6. Check if we got a cue
        guard let cue = cues.first else {
            return .fail("No fixtures matched the targets")
        }
        
        // 7. Encode and return result
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys]
            let data = try encoder.encode([cue])
            return .ok(String(data: data, encoding: .utf8)!)
        } catch {
            return .fail("Could not encode cue")
        }
    }
}