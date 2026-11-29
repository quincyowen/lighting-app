import Foundation

public enum RotationSpeed {
    public struct Ranges: Equatable {
        public let stop: ClosedRange<Int>
        public let cw: ClosedRange<Int>
        public let ccw: ClosedRange<Int>
        public let cwFastAtHigh: Bool
        public let ccwFastAtHigh: Bool
        public init(stop: ClosedRange<Int>, cw: ClosedRange<Int>, ccw: ClosedRange<Int>, cwFastAtHigh: Bool, ccwFastAtHigh: Bool) {
            self.stop = stop
            self.cw = cw
            self.ccw = ccw
            self.cwFastAtHigh = cwFastAtHigh
            self.ccwFastAtHigh = ccwFastAtHigh
        }
    }
    
    private static func clamped(_ value: Double, to range: ClosedRange<Double>) -> Double {
        return max(range.lowerBound, min(range.upperBound, value))
    }
    
    public static func value(speed: Double, ranges: Ranges) -> Int {
        let s = clamped(speed, to: -1...1)
        
        if s == 0 {
            return ranges.stop.lowerBound
        } else if s > 0 {
            // CW direction
            let slow = ranges.cwFastAtHigh ? ranges.cw.lowerBound : ranges.cw.upperBound
            let fast = ranges.cwFastAtHigh ? ranges.cw.upperBound : ranges.cw.lowerBound
            return slow + Int((Double(fast - slow) * Double(s)).rounded())
        } else {
            // CCW direction
            let slow = ranges.ccwFastAtHigh ? ranges.ccw.lowerBound : ranges.ccw.upperBound
            let fast = ranges.ccwFastAtHigh ? ranges.ccw.upperBound : ranges.ccw.lowerBound
            return slow + Int((Double(fast - slow) * Double(-s)).rounded())
        }
    }
    
    public static func speed(forValue v: Int, ranges: Ranges) -> Double? {
        if ranges.stop.contains(v) {
            return 0
        } else if ranges.cw.contains(v) {
            let slow = ranges.cwFastAtHigh ? ranges.cw.lowerBound : ranges.cw.upperBound
            let fast = ranges.cwFastAtHigh ? ranges.cw.upperBound : ranges.cw.lowerBound
            let t = fast == slow ? 1.0 : Double(v - slow) / Double(fast - slow)
            return t
        } else if ranges.ccw.contains(v) {
            let slow = ranges.ccwFastAtHigh ? ranges.ccw.lowerBound : ranges.ccw.upperBound
            let fast = ranges.ccwFastAtHigh ? ranges.ccw.upperBound : ranges.ccw.lowerBound
            let t = fast == slow ? 1.0 : Double(v - slow) / Double(fast - slow)
            return -t
        } else {
            return nil
        }
    }
}