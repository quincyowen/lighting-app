import Foundation

public enum EnergyBand: String, CaseIterable {
    case calm = "Calm", medium = "Medium", high = "High"
    
    public static func band(for energy: Double) -> EnergyBand {
        if energy < 0 || energy.isNaN {
            return .calm
        } else if energy < 0.34 {
            return .calm
        } else if energy < 0.67 {
            return .medium
        } else {
            return .high
        }
    }
    
    public var representative: Double {
        switch self {
        case .calm:
            return 0.17
        case .medium:
            return 0.5
        case .high:
            return 0.84
        }
    }
}