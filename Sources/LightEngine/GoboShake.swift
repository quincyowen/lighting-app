import Foundation

public enum GoboShake {
    /// DMX value for wheel slot `slot` with shake 0...1 (0 = static gobo).
    public static func dmx(_ ranges: [CapabilityRange], slot: String, shake: Double) -> Int?
    {
        let s = clamp(shake, 0...1)
        let lowerSlot = slot.lowercased()
        
        // Find first range for the given slot with matching kind
        if s == 0 {
            // Static gobo: find first "gobo" range
            for range in ranges {
                if range.kind == "gobo" && range.wheelSlot?.lowercased() == lowerSlot {
                    return (range.dmxFrom + range.dmxTo) / 2
                }
            }
        } else {
            // Shaking gobo: find first "goboShake" range
            for range in ranges {
                if range.kind == "goboShake" && range.wheelSlot?.lowercased() == lowerSlot {
                    let diff = Double(range.dmxTo - range.dmxFrom)
                    let value = range.dmxFrom + Int((diff * s).rounded())
                    return value
                }
            }
        }
        
        return nil
    }
    
    /// wheelSlot of the first \"gobo\" or \"goboShake\" range holding value.
    public static func slot(_ ranges: [CapabilityRange], value: Int) -> String?
    {
        for range in ranges {
            if (range.kind == "gobo" || range.kind == "goboShake") && range.wheelSlot != nil {
                if range.dmxFrom <= value && value <= range.dmxTo {
                    return range.wheelSlot
                }
            }
        }
        return nil
    }
    
    /// Shake amount 0...1 for value (0 when value is not in a \"goboShake\" range).
    public static func shake(_ ranges: [CapabilityRange], value: Int) -> Double
    {
        for range in ranges {
            if range.kind == "goboShake" {
                if range.dmxFrom <= value && value <= range.dmxTo {
                    if range.dmxFrom == range.dmxTo {
                        return 1
                    } else {
                        return Double(value - range.dmxFrom) / Double(range.dmxTo - range.dmxFrom)
                    }
                }
            }
        }
        return 0
    }
    
    private static func clamp(_ value: Double, _ range: ClosedRange<Double>) -> Double {
        return max(range.lowerBound, min(range.upperBound, value))
    }
}