import Foundation

public enum RangeRemap {
    public static func remap(_ value: Double, fromLow: Double, fromHigh: Double, toLow: Double, toHigh: Double, clamp: Bool) -> Double {
        if fromHigh == fromLow {
            return toLow
        }
        
        var t = (value - fromLow) / (fromHigh - fromLow)
        
        if clamp {
            t = min(max(t, 0), 1)
        }
        
        return toLow + (toHigh - toLow) * t
    }
}