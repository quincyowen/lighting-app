import Foundation

public enum QLabOSC {
    public static let port = 53000
    public enum Command: Equatable {
        case go, stop, pause, resume, panic
        case start(cue: String)
        case stopCue(cue: String)
        case select(cue: String)
    }
}

public extension QLabOSC {
    static func isUsableCueNumber(_ cue: String) -> Bool {
        guard !cue.isEmpty else {
            return false
        }
        
        let invalidCharacters = CharacterSet(charactersIn: " #*,/?[]{}")
        return cue.rangeOfCharacter(from: invalidCharacters) == nil
    }
    
    static func address(_ command: Command, workspace: String? = nil) -> String? {
        // Check if workspace is valid if provided
        if let workspace = workspace, !workspace.isEmpty {
            guard isUsableCueNumber(workspace) else {
                return nil
            }
        }
        
        // Get the base path for the command
        let basePath: String
        switch command {
        case .go:
            basePath = "/go"
        case .stop:
            basePath = "/stop"
        case .pause:
            basePath = "/pause"
        case .resume:
            basePath = "/resume"
        case .panic:
            basePath = "/panic"
        case .start(let cue):
            guard isUsableCueNumber(cue) else {
                return nil
            }
            basePath = "/cue/\(cue)/start"
        case .stopCue(let cue):
            guard isUsableCueNumber(cue) else {
                return nil
            }
            basePath = "/cue/\(cue)/stop"
        case .select(let cue):
            guard isUsableCueNumber(cue) else {
                return nil
            }
            basePath = "/select/\(cue)"
        }
        
        // Add workspace prefix if provided
        if let workspace = workspace, !workspace.isEmpty {
            return "/workspace/\(workspace)\(basePath)"
        }
        
        return basePath
    }
}