import Foundation

public enum FadeCurveKind: String, Equatable, CaseIterable {
    case linear, easeIn, easeOut, easeInOut, snapStart, snapEnd
}

public enum FadeCurve {
    public static func value(_ kind: FadeCurveKind, _ x: Double) -> Double {
        let c = min(1, max(0, x))
        switch kind {
        case .linear:
            return c
        case .easeIn:
            return c * c
        case .easeOut:
            return 1 - (1 - c) * (1 - c)
        case .easeInOut:
            if c < 0.5 {
                return 2 * c * c
            } else {
                return 1 - 2 * (1 - c) * (1 - c)
            }
        case .snapStart:
            return c > 0 ? 1 : 0
        case .snapEnd:
            return c >= 1 ? 1 : 0
        }
    }
    
    public static func discrete(_ x: Double) -> Double {
        let c = min(1, max(0, x))
        return c >= 0.5 ? 1 : 0
    }
    
    public static func blend(from a: Double, to b: Double, x: Double, kind: FadeCurveKind) -> Double {
        return a + (b - a) * value(kind, x)
    }
}