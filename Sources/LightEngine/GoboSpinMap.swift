import Foundation

public enum GoboSpinMap {
    /// DMX value 0...255 for a spin speed -1...1 (negative = counter-clockwise, 0 = stop).
    public static func dmx(speed: Double, stop: Int, cwSlow: Int, cwFast: Int, ccwSlow: Int, ccwFast: Int) -> Int {
        let s = min(max(speed, -1), 1)
        if abs(s) < 0.001 { return stop }
        var value = 0.0
        if s > 0 {
            value = Double(cwSlow) + Double(cwFast - cwSlow) * s
        } else {
            value = Double(ccwSlow) + Double(ccwFast - ccwSlow) * (-s)
        }
        return min(max(Int(value.rounded()), 0), 255)
    }

    /// Signed speed -1...1 back from a DMX value (0 when it is outside both ranges).
    public static func speed(dmx: Int, cwSlow: Int, cwFast: Int, ccwSlow: Int, ccwFast: Int) -> Double {
        if dmx >= min(cwSlow, cwFast) && dmx <= max(cwSlow, cwFast) {
            return cwFast == cwSlow ? 1 : Double(dmx - cwSlow) / Double(cwFast - cwSlow)
        }
        if dmx >= min(ccwSlow, ccwFast) && dmx <= max(ccwSlow, ccwFast) {
            let v = ccwFast == ccwSlow ? 1 : Double(dmx - ccwSlow) / Double(ccwFast - ccwSlow)
            return -v
        }
        return 0
    }
}
