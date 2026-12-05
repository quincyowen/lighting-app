import Foundation

public enum FaderTaper {
    public static func value(position: Double, exponent: Double) -> Double {
        let e = max(exponent, 0.1)
        return pow(min(max(position, 0), 1), e)
    }
    
    public static func position(value: Double, exponent: Double) -> Double {
        let e = max(exponent, 0.1)
        return pow(min(max(value, 0), 1), 1 / e)
    }
}