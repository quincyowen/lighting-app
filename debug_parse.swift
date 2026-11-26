import Foundation

// Debugging function to test parsing manually
func debugParse(_ address: String, _ args: [Double] = []) -> String {
    let parts = address.split(separator: "/").map { String($0) }.filter { !$0.isEmpty }
    print("Address: \(address)")
    print("Parts: \(parts)")
    print("Number of parts: \(parts.count)")
    
    if parts.isEmpty {
        return "nil"
    }
    
    switch parts[0] {
    case "live":
        print("Processing live command")
        if parts.count >= 2 {
            print("Parts count >= 2")
            // Check for cuelist commands first (/live/start, /live/nextCue, etc.)
            if parts.count == 2 {
                let action = parts[1]
                print("Single part command: \(action)")
                let validActions = ["start", "stop", "toggle", "pause", "resume", "togglePaused", "nextCue", "previousCue"]
                if validActions.contains(action) {
                    print("Valid cuelist action")
                    return ".cuelist(\"\(action)\", fade: \(args.first ?? 0.0))"
                }
            } else if parts.count >= 4 && parts[1] == "select" {
                print("Select command")
                return ".selectPage(\"\(parts[2])\", fade: \(args.first ?? 0.0))"
            } else if parts.count >= 6 && parts[3] == "cue" {
                print("Cue command")
                // /live/<page>/cue/<cue>/<action> [fade]
                // or /live/<page>/frame/<frame>/cue/<cue>/<action> [fade]
                let page = parts[1].replacingOccurrences(of: "_", with: " ")
                let frame: String?
                let cue: String
                let action: String
                
                if parts.count >= 8 && parts[2] == "frame" {
                    print("Frame command")
                    frame = parts[3].replacingOccurrences(of: "_", with: " ")
                    cue = parts[6].replacingOccurrences(of: "_", with: " ")
                    action = parts[7]
                } else {
                    print("Direct cue command")
                    frame = nil
                    cue = parts[4].replacingOccurrences(of: "_", with: " ")
                    action = parts[5]
                }
                
                print("Page: \(page)")
                print("Cue: \(cue)")
                print("Action: \(action)")
                return ".cue(page: \"\(page)\", frame: \(frame ?? "nil"), cue: \"\(cue)\", action: .\(action), fade: \(args.first ?? 0.0))"
            }
        }
    default:
        break
    }
    
    return "nil"
}

// Test cases from the failing test
print("Test 1:")
debugParse("/live/Sunday/cue/Walk_In/activate")

print("\nTest 2:")
debugParse("/live/selected/cue/Blackout/toggle", [2.0])

print("\nTest 3:")
debugParse("/live/Sunday/frame/Wash/cue/Blue/deactivate")

print("\nTest 4:")
debugParse("/live/Sunday/cue/Blue/intensity", [0.5])

print("\nTest 5:")
debugParse("/live/Song_2/select")

print("\nTest 6:")
debugParse("/live/start")