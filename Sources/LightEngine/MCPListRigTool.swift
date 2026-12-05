import Foundation

public enum MCPListRigTool {
    public static let spec: MCPToolSpec = MCPToolSpec(
        name: "list_rig",
        description: "List the rig: fixtures (id, name, type, attributes), groups (id, name, ordered fixtures) and playbacks (id, name).",
        fields: []
    )
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        // Validate arguments
        if let error = spec.validate(args) {
            return .fail(error)
        }
        
        // Get fixtures with their types and attributes
        var fixtures: [[String: Any]] = []
        for fixture in engine.show.fixtures {
            let type = engine.show.fixtureTypes.first { $0.id == fixture.typeID }
            let typeName = type?.name ?? fixture.typeID
            
            let channels = engine.channels(of: fixture.id)
            let attributes = channels.map { $0.attribute }
            
            fixtures.append([
                "id": fixture.id,
                "name": fixture.name,
                "type": typeName,
                "attributes": attributes
            ])
        }
        
        // Get groups with their fixtures
        var groups: [[String: Any]] = []
        for group in engine.show.groups {
            let groupFixtures = engine.fixtures(inGroup: group.id)
            groups.append([
                "id": group.id,
                "name": group.name,
                "fixtures": groupFixtures
            ])
        }
        
        // Get playbacks
        var playbacks: [[String: Any]] = []
        for playback in engine.show.playbacks {
            playbacks.append([
                "id": playback.id,
                "name": playback.name
            ])
        }
        
        let result = [
            "fixtures": fixtures,
            "groups": groups,
            "playbacks": playbacks
        ]
        
        return .ok(MCPArgs.json(result))
    }
}