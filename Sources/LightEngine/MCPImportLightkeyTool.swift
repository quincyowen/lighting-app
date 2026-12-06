import Foundation

/// Reads a user's own .lightkeyproj and reports what would import. With `out`, writes the show JSON there.
public enum MCPImportLightkeyTool {
    public static let spec = MCPToolSpec(name: "import_lightkey", description: "Import a Lightkey project (.lightkeyproj) from a path on this computer. Returns what was imported, approximated, and skipped. Give out to write the converted show JSON to that path; the running show is not changed.", fields: [
        ArgSchema.Field(name: "path", kind: .string, required: true),
        ArgSchema.Field(name: "out", kind: .string),
    ])

    public static func call(_ args: [String: Any]) -> MCPToolResult {
        if let message = spec.validate(args) { return .fail(message) }
        let path = (MCPArgs.string(args, "path")! as NSString).expandingTildeInPath
        guard path.lowercased().hasSuffix(".lightkeyproj") else { return .fail("path must be a .lightkeyproj file") }
        do {
            let url = URL(fileURLWithPath: path)
            let data = try Data(contentsOf: url)
            guard case .show(let show, let report) = try ShowImport.importData(data, filename: url.lastPathComponent) else {
                return .fail("\(url.lastPathComponent) is not a Lightkey project")
            }
            var text = report.notes.joined(separator: "\n")
            if let out = MCPArgs.string(args, "out"), !out.isEmpty {
                let encoder = JSONEncoder()
                encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
                let target = URL(fileURLWithPath: (out as NSString).expandingTildeInPath)
                guard !FileManager.default.fileExists(atPath: target.path) else { return .fail("\(target.path) already exists; pick a new file name") }
                try encoder.encode(show).write(to: target)
                text += "\nWrote \(target.path)"
            }
            return .ok(text)
        } catch {
            return .fail(String(describing: error))
        }
    }
}
