import Foundation

public enum MCPSuggestEnergiesTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "suggest_energies",
        description: "Suggest an energy (0...1) for each song section from its name (Verse, Pre-Chorus, Chorus, Bridge...). Pass the result as energies to build_song_look or build_song_cues.",
        fields: [
            ArgSchema.Field(name: "sections", kind: .array, required: true)
        ]
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        let sections = MCPArgs.strings(args, "sections")
        
        if sections.isEmpty {
            return .fail("No sections")
        }
        
        let energies = SectionEnergy.guesses(sections)
        
        let jsonObject: [String: Any] = [
            "sections": sections,
            "energies": energies
        ]
        
        do {
            let data = try JSONSerialization.data(withJSONObject: jsonObject, options: [.sortedKeys])
            guard let text = String(data: data, encoding: .utf8) else {
                return .fail("Could not encode energies")
            }
            return .ok(text)
        } catch {
            return .fail("Could not encode energies")
        }
    }
}