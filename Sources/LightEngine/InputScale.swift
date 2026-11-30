import Foundation

public struct InputScale: Equatable {
    public var low: Double
    public var high: Double
    public var invert: Bool
    public var exponent: Double
    
    public init(low: Double = 0, high: Double = 1, invert: Bool = false, exponent: Double = 1) {
        self.low = low
        self.high = high
        self.invert = invert
        self.exponent = exponent
    }
    
    public func normalized(_ raw: Double) -> Double {
        if high == low {
            return 0
        }
        
        var t = (raw - low) / (high - low)
        t = max(0, min(1, t)) // clamp to 0...1
        
        if invert {
            t = 1 - t
        }
        
        if exponent > 0 {
            t = pow(t, exponent)
        }
        
        return t
    }
    
    public func raw(_ level: Double) -> Double {
        var l = max(0, min(1, level)) // clamp to 0...1
        
        var e: Double
        if exponent > 0 {
            e = pow(l, 1 / exponent)
        } else {
            e = l
        }
        
        if invert {
            e = 1 - e
        }
        
        return low + (high - low) * e
    }
}