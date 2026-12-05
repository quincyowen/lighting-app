import Foundation

public enum MCPImportCuesTool {
    public static let spec = MCPToolSpec(name: "import_cues", description: "Add cues (the JSON that build_song_cues or capture_cue returned) to the show file. A backup of the old file is kept next to it.", fields: [
        ArgSchema.Field(name: "cues", kind: .string, required: true),
    ])

    public static func call(showPath: String, _ args: [String: Any]) -> MCPToolResult {
        if let message = spec.validate(args) { return .fail(message) }
        do {
            let r = try ShowCueFile.importCues(showPath: showPath, cuesJSON: MCPArgs.string(args, "cues")!)
            var text = "Imported \(r.cueCount) cue(s)"
            if let playback = r.playbackID { text += " into playback \(playback)" }
            return .ok(text + ". Backup: \(r.backupPath)")
        } catch {
            return .fail(String(describing: error))
        }
    }
}
