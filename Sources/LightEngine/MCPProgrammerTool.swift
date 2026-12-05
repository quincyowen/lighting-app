import Foundation

public enum MCPProgrammerTool {
    public static let spec: MCPToolSpec = {
        let actionField = ArgSchema.Field(
            name: "action",
            kind: .string,
            required: true,
            allowed: ["clear", "blackout_on", "blackout_off", "grand_master"]
        )
        let targetsField = ArgSchema.Field(
            name: "targets",
            kind: .array,
            required: false
        )
        let levelField = ArgSchema.Field(
            name: "level",
            kind: .number,
            required: false
        )
        return MCPToolSpec(
            name: "programmer",
            description: "Clear the programmer (all, or only some fixtures or groups), switch blackout on or off, or set the grand master (level 0...1).",
            fields: [actionField, targetsField, levelField]
        )
    }()
    
    public static func call(_ engine: Engine, _ args: [String: Any]) -> MCPToolResult {
        let validationError = spec.validate(args)
        if let error = validationError {
            return .fail(error)
        }
        
        guard let action = args["action"] as? String else {
            return .fail("action must be one of clear, blackout_on, blackout_off, grand_master")
        }
        
        switch action {
        case "clear":
            let targets = MCPArgs.strings(args, "targets")
            if targets.isEmpty {
                engine.clearProgrammer()
                return .ok("Programmer cleared")
            } else {
                let ids = engine.resolveTargets(targets)
                if ids.isEmpty {
                    return .fail("No fixtures in: " + targets.joined(separator: ", "))
                } else {
                    engine.clearProgrammer(fixtures: Set(ids))
                    return .ok("Cleared " + ids.joined(separator: ", "))
                }
            }
            
        case "blackout_on":
            engine.setBlackout(true)
            return .ok("Blackout on")
            
        case "blackout_off":
            engine.setBlackout(false)
            return .ok("Blackout off")
            
        case "grand_master":
            guard let level = MCPArgs.number(args, "level") else {
                return .fail("grand_master needs level")
            }
            engine.setGrandMaster(level)
            return .ok("Grand master \(Int((level * 100).rounded()))%")
            
        default:
            return .fail("action must be one of clear, blackout_on, blackout_off, grand_master")
        }
    }
}