import Foundation

public enum QuitStep: Equatable {
    case activate([String])
    case wait(Double)
    case zeroDimmers
    case lampOff
    case zeroAll
}

public enum QuitSequence {
}

public extension QuitSequence {
    static func plan(activateBeforeQuit: [String], zeroDimmers: Bool, lampOff: Bool, zeroAll: Bool) -> [QuitStep] {
        var steps: [QuitStep] = []
        
        if !activateBeforeQuit.isEmpty {
            steps.append(.activate(activateBeforeQuit))
            steps.append(.wait(0.5))
        }
        
        if zeroDimmers {
            steps.append(.zeroDimmers)
        }
        
        if lampOff {
            steps.append(.lampOff)
        }
        
        if zeroAll {
            steps.append(.zeroAll)
        }
        
        return steps
    }
    
    static func startupActive(playbacks: [String], activateAtStartup: Set<String>, restore: Bool, saved: [String]) -> [String] {
        if restore && !saved.isEmpty {
            return saved
        }
        
        return playbacks.filter { activateAtStartup.contains($0) }
    }
}