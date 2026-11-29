import Foundation

public struct AxisCalibration: Equatable {
    public var rangeDegrees: Double
    public var invert: Bool
    public var offsetDegrees: Double
    
    public init(rangeDegrees: Double, invert: Bool = false, offsetDegrees: Double = 0) {
        self.rangeDegrees = rangeDegrees
        self.invert = invert
        self.offsetDegrees = offsetDegrees
    }
    
    public func degrees(forValue v: Double) -> Double {
        var a = (v - 0.5) * rangeDegrees
        if invert {
            a = -a
        }
        return a + offsetDegrees
    }
    
    public func value(forDegrees d: Double) -> Double {
        if rangeDegrees <= 0 {
            return 0.5
        }
        var a = d - offsetDegrees
        if invert {
            a = -a
        }
        var v = a / rangeDegrees + 0.5
        if v < 0 {
            v = 0
        } else if v > 1 {
            v = 1
        }
        return v
    }
}