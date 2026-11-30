import Foundation

public enum PhysicalValue {
    public static func physical(_ range: CapabilityRange, dmx: Int) -> Double? {
        // Return nil if range is invalid
        guard let pf = range.physicalFrom, let pt = range.physicalTo else {
            return nil
        }
        
        // Return nil if DMX range is invalid
        guard range.dmxFrom <= range.dmxTo else {
            return nil
        }
        
        // Return nil if dmx is outside the range
        guard range.dmxFrom <= dmx && dmx <= range.dmxTo else {
            return nil
        }
        
        // Special case: single DMX value
        if range.dmxFrom == range.dmxTo {
            return pf
        }
        
        // Calculate the normalized position (t) in the DMX range
        let t = Double(dmx - range.dmxFrom) / Double(range.dmxTo - range.dmxFrom)
        
        // Interpolate the physical value
        return pf + (pt - pf) * t
    }
    
    public static func dmx(_ range: CapabilityRange, physical: Double) -> Int? {
        // Return nil if range is invalid
        guard let pf = range.physicalFrom, let pt = range.physicalTo else {
            return nil
        }
        
        // Special case: single physical value (flat range)
        if pf == pt {
            // Check if physical value matches the flat range
            if abs(physical - pf) <= 1e-9 {
                return range.dmxFrom
            } else {
                return nil
            }
        }
        
        // Calculate the normalized position (t) in the physical range
        let t = (physical - pf) / (pt - pf)
        
        // Check bounds
        if t < -1e-9 || t > 1 + 1e-9 {
            return nil
        }
        
        // Calculate DMX value and round to nearest integer
        let dmx = Double(range.dmxFrom) + Double(range.dmxTo - range.dmxFrom) * min(1, max(0, t))
        return Int(dmx.rounded())
    }
    
    /// First range in the list that can produce the physical value.
    public static func find(_ ranges: [CapabilityRange], physical: Double) -> Int? {
        for (index, range) in ranges.enumerated() {
            if let dmx = dmx(range, physical: physical) {
                return dmx
            }
        }
        return nil
    }
}