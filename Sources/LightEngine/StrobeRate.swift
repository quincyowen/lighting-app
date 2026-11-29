import Foundation

public enum StrobeRate {
    public struct Range: Equatable {
        public var dmxLow: Int
        public var dmxHigh: Int
        public var hzLow: Double
        public var hzHigh: Double
        public init(dmxLow: Int, dmxHigh: Int, hzLow: Double, hzHigh: Double) {
            self.dmxLow = dmxLow
            self.dmxHigh = dmxHigh
            self.hzLow = hzLow
            self.hzHigh = hzHigh
        }
    }
    
    public static func dmx(hz: Double, range: Range) -> Int {
        let minHz = min(range.hzLow, range.hzHigh)
        let maxHz = max(range.hzLow, range.hzHigh)
        
        let clampedHz = max(minHz, min(maxHz, hz))
        
        let t: Double
        if range.hzHigh == range.hzLow {
            t = 0
        } else {
            t = (clampedHz - range.hzLow) / (range.hzHigh - range.hzLow)
        }
        
        let result = Double(range.dmxLow) + t * Double(range.dmxHigh - range.dmxLow)
        return Int(result.rounded())
    }
    
    public static func hz(dmx: Int, range: Range) -> Double? {
        let minDMX = min(range.dmxLow, range.dmxHigh)
        let maxDMX = max(range.dmxLow, range.dmxHigh)
        
        if dmx < minDMX || dmx > maxDMX {
            return nil
        }
        
        let t: Double
        if range.dmxHigh == range.dmxLow {
            t = 0
        } else {
            t = Double(dmx - range.dmxLow) / Double(range.dmxHigh - range.dmxLow)
        }
        
        return range.hzLow + t * (range.hzHigh - range.hzLow)
    }
    
    public static func label(hz: Double) -> String {
        if hz <= 0 {
            return "Off"
        }
        
        // Format to 1 decimal place, then remove trailing .0
        let formatted = String(format: "%.1f", hz)
        var result = formatted
        if formatted.hasSuffix(".0") {
            result = String(formatted.dropLast(2))
        }
        return "\(result) Hz"
    }
}