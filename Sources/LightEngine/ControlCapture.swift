import Foundation

public enum ControlKind: Equatable {
    case unknown
    case button
    case fader
    case wheel
}

public enum ControlCapture {
    public static func detect(_ values: [Int]) -> ControlKind {
        // values empty -> .unknown
        if values.isEmpty {
            return .unknown
        }
        
        let s = Set(values)
        
        // If s is a subset of [0, 127] -> .button
        if s.isSubset(of: [0, 127]) {
            return .button
        }
        
        // If s is a subset of [1, 63, 65, 127] -> .wheel
        if s.isSubset(of: [1, 63, 65, 127]) {
            return .wheel
        }
        
        // If s.count >= 3 -> .fader
        if s.count >= 3 {
            return .fader
        }
        
        // Otherwise -> .unknown
        return .unknown
    }
}