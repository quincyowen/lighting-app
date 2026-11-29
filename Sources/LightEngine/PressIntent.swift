import Foundation

public enum PressIntent {
    public enum Kind: Equatable { case tap, hold }
    
    public static func kind(pressedAt: Double, releasedAt: Double, holdThreshold: Double = 0.3) -> Kind {
        let duration = releasedAt - pressedAt
        return duration < holdThreshold ? .tap : .hold
    }
    
    public static func stateAfter(press: Kind, wasOn: Bool) -> Bool {
        switch press {
        case .tap:
            return !wasOn
        case .hold:
            return wasOn
        }
    }
}