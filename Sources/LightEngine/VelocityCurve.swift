import Foundation

public enum VelocityCurve: String, CaseIterable, Codable {
    case linear, soft, hard, fixed
    
    public func apply(velocity: Int) -> Double {
        let v = max(0, min(velocity, 127))
        let x = Double(v) / 127.0
        
        switch self {
        case .linear:
            return x
        case .soft:
            return x.squareRoot()
        case .hard:
            return x * x
        case .fixed:
            return v > 0 ? 1 : 0
        }
    }
}
