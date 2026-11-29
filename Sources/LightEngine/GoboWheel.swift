import Foundation

public enum GoboWheel {
    /// DMX value at the centre of slot `index` (0-based) when `slots` slots share low...high evenly.
    public static func value(slot index: Int, slots: Int, low: Int, high: Int) -> Int? {
        guard slots >= 1 && high >= low else {
            return nil
        }
        
        guard index >= 0 && index < slots else {
            return nil
        }
        
        let width = Double(high - low + 1) / Double(slots)
        return low + Int((Double(index) + 0.5) * width)
    }
    
    /// Slot (0-based) that a DMX value falls in.
    public static func slot(forValue value: Int, slots: Int, low: Int, high: Int) -> Int? {
        guard slots >= 1 && high >= low else {
            return nil
        }
        
        guard value >= low && value <= high else {
            return nil
        }
        
        let width = Double(high - low + 1) / Double(slots)
        return min(slots - 1, Int(Double(value - low) / width))
    }
    
    /// Step from index by step slots, wrapping in both directions.
    public static func next(_ index: Int, slots: Int, step: Int) -> Int {
        guard slots >= 1 else {
            return 0
        }
        
        return ((index + step) % slots + slots) % slots
    }
}