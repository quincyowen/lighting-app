import Foundation

// Copy of the LightkeyOSC implementation from the file
public enum LightkeyCueAction: String, Equatable {
    case activate, deactivate, toggle
}

public enum LightkeyPaletteAction: String, Equatable {
    case activate, deactivate, toggle, start, stop
}

public enum LightkeyOSCCommand: Equatable {
    case cue(page: String, frame: String?, cue: String, action: LightkeyCueAction, fade: Double?)
    case cueIntensity(page: String, cue: String, value: Double)
    case selectPage(String, fade: Double?)
    case cuelist(String, fade: Double?)          // start stop toggle pause resume togglePaused nextCue previousCue
    case palette(path: [String], action: LightkeyPaletteAction)
    case master(Double)
    case output(String)                          // enterBlind exitBlind cancelBlind toggleBlind freeze unfreeze toggleFreeze
    case beat(String)                            // tap sync syncDownbeat halve double
    case tempo(Double)
}

public enum LightkeyOSC {
    /// \"_\" in an OSC path component means a space in the Lightkey name.
    public static func name(_ component: String) -> String {
        return component.replacingOccurrences(of: "_", with: " ")
    }
    
    public static func parse(address: String, arguments: [Double]) -> LightkeyOSCCommand? {
        let parts = address.split(separator: "/").map { String($0) }.filter { !$0.isEmpty }
        
        print("DEBUG: Address='\(address)', parts=\(parts)")
        
        guard !parts.isEmpty else { return nil }
        
        switch parts[0] {
        case "live":
            // Handle cuelist commands (/live/start, /live/nextCue, etc.)
            if parts.count == 2 {
                let action = parts[1]
                let validActions = ["start", "stop", "toggle", "pause", "resume", "togglePaused", "nextCue", "previousCue"]
                if validActions.contains(action) {
                    return .cuelist(action, fade: arguments.first)
                }
            }
            
            // Handle /live/<page>/select
            if parts.count >= 3 && parts[2] == "select" {
                let page = name(parts[1])
                return .selectPage(page, fade: arguments.first)
            }
            
            // Handle cue commands - check both frame-based and direct cue patterns
            // Format: /live/<page>/cue/<cue>/<action> (5 parts) or /live/<page>/frame/<frame>/cue/<cue>/<action> (7 parts)
            if parts.count >= 5 {
                let page = name(parts[1])
                
                print("DEBUG: Processing live command with \(parts.count) parts")
                print("DEBUG: parts[2] = '\(parts[2])'")
                
                // Check for frame-based cue pattern first: /live/<page>/frame/<frame>/cue/<cue>/<action>
                if parts.count >= 7 && parts[2] == "frame" && parts[4] == "cue" {
                    let frame = name(parts[3])
                    let cue = name(parts[5])
                    let action = parts[6]
                    print("DEBUG: Frame-based cue pattern")
                    guard let cueAction = LightkeyCueAction(rawValue: action) else { return nil }
                    return .cue(page: page, frame: frame, cue: cue, action: cueAction, fade: arguments.first)
                }
                // Check for direct cue pattern: /live/<page>/cue/<cue>/<action>
                else if parts[2] == "cue" {
                    let cue = name(parts[3])
                    let action = parts[4]
                    print("DEBUG: Direct cue pattern")
                    guard let cueAction = LightkeyCueAction(rawValue: action) else { return nil }
                    return .cue(page: page, frame: nil, cue: cue, action: cueAction, fade: arguments.first)
                }
            }
            
            // Handle intensity commands
            // Format: /live/<page>/cue/<cue>/intensity (6 parts)
            if parts.count >= 6 && parts[2] == "cue" && parts[5] == "intensity" {
                let page = name(parts[1])
                let cue = name(parts[3])
                let value = arguments.first ?? 0.0
                print("DEBUG: Intensity pattern")
                return .cueIntensity(page: page, cue: cue, value: value)
            }
            
        case "palette":
            guard parts.count >= 2 else { return nil }
            
            print("DEBUG: Processing palette command with \(parts.count) parts")
            // Extract action from last component
            let action = parts.last!
            print("DEBUG: Palette action='\(action)'")
            if let paletteAction = LightkeyPaletteAction(rawValue: action) {
                // Extract path components (all but last), applying name conversion to each
                let path = Array(parts[1..<parts.count-1]).map(name)
                print("DEBUG: Palette path=\(path)")
                return .palette(path: path, action: paletteAction)
            }
            
        case "output":
            guard parts.count >= 2 else { return nil }
            
            let command = parts[1]
            if command == "master", let value = arguments.first {
                // /output/master <value>
                return .master(value)
            } else {
                // /output/<command> (with optional fade argument) - check if it's a valid output command
                let validCommands = ["enterBlind", "exitBlind", "cancelBlind", "toggleBlind", 
                                    "freeze", "unfreeze", "toggleFreeze"]
                if validCommands.contains(command) {
                    return .output(command)
                }
            }
            
        case "beat":
            guard parts.count >= 2 else { return nil }
            
            let command = parts[1]
            if command == "tempo", let value = arguments.first {
                // /beat/tempo <value>
                return .tempo(value)
            } else {
                // /beat/<command>
                let validCommands = ["tap", "sync", "syncDownbeat", "halve", "double"]
                if validCommands.contains(command) {
                    return .beat(command)
                }
            }
        default:
            break
        }
        
        print("DEBUG: No match found")
        return nil
    }
}

// Test cases from the failing tests
print("=== Testing /live/Sunday/cue/Blue/intensity ===")
let result1 = LightkeyOSC.parse(address: "/live/Sunday/cue/Blue/intensity", arguments: [0.5])
print("Result: \(String(describing: result1))")

print("\n=== Testing /palette/Colors/Deep_Blue/activate ===")
let result2 = LightkeyOSC.parse(address: "/palette/Colors/Deep_Blue/activate", arguments: [])
print("Result: \(String(describing: result2))")