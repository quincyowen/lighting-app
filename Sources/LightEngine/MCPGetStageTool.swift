import Foundation

public enum MCPGetStageTool {
    public static let spec = MCPToolSpec(name: "get_stage", description: "Describe the stage picture the console is drawing right now: each fixture's stage position (x 0 stage left to 1 stage right, y 0 upstage to 1 downstage), dimmer, color and owning playback. Optional match filters by part of a fixture id or name.", fields: [
        ArgSchema.Field(name: "match", kind: .string),
    ])

    public static func line(_ fixture: FixtureRender) -> String {
        let x = String(format: "%.2f", fixture.stageX)
        let y = String(format: "%.2f", fixture.stageY)
        let d = Int((fixture.dimmer * 100).rounded())
        let r = Int((fixture.red * 255).rounded())
        let g = Int((fixture.green * 255).rounded())
        let b = Int((fixture.blue * 255).rounded())
        var text = "\(fixture.id) \(fixture.name) at \(x),\(y): dimmer \(d)%, rgb \(r) \(g) \(b)"
        if let owner = fixture.owner { text += ", from \(owner)" }
        return text
    }

    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        if let message = spec.validate(args) { return .fail(message) }
        guard let frame = engine.rendered else { return .fail("Nothing rendered yet") }
        let m = (MCPArgs.string(args, "match") ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let rows = frame.fixtures.filter { m.isEmpty || $0.id.lowercased().contains(m) || $0.name.lowercased().contains(m) }
        if rows.isEmpty { return .ok("No fixtures match") }
        var lines = rows.map(line)
        if frame.blackout { lines.insert("Blackout on", at: 0) }
        return .ok(lines.joined(separator: "\n"))
    }
}
