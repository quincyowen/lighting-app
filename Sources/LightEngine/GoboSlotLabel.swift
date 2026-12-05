import Foundation

public enum GoboSlotLabel {
    public static func label(slot: Int, slots: Int) -> String {
        if slot == 0 {
            return "Open"
        } else if slot > 0 && slot <= slots {
            return "Gobo \(slot)"
        } else {
            return "Slot \(slot)"
        }
    }
    
    public static func slot(forValue value: Double, slots: Int) -> Int {
        if slots < 1 {
            return 0
        }
        let clampedValue = min(max(value, 0), 1)
        let result = Int(clampedValue * Double(slots + 1))
        return min(slots, result)
    }
    
    public static func value(forSlot slot: Int, slots: Int) -> Double {
        if slots < 1 {
            return 0
        }
        let clampedSlot = min(max(slot, 0), slots)
        return (Double(clampedSlot) + 0.5) / Double(slots + 1)
    }
}