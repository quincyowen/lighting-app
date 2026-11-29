import Foundation

public enum DMXTiming {
    public static func frameMicroseconds(slots: Int, breakUS: Double = 176, mabUS: Double = 12) -> Double {
        let clampedSlots = max(1, min(512, slots))
        return breakUS + mabUS + Double(clampedSlots + 1) * 44
    }
    
    public static func maxRefreshHz(slots: Int) -> Double {
        return 1_000_000 / frameMicroseconds(slots: slots)
    }
    
    /// Largest slot count (1...512) that can still refresh at least this often; 0 when none can.
    public static func slotsFor(refreshHz: Double) -> Int {
        for slots in stride(from: 512, through: 1, by: -1) {
            if maxRefreshHz(slots: slots) >= refreshHz {
                return slots
            }
        }
        return 0
    }
}