import Foundation

public enum DMXSlotRange {
    public static func range(start: Int, footprint: Int) -> ClosedRange<Int>? {
        if footprint < 1 || start < 1 || start + footprint - 1 > 512 {
            return nil
        }
        return start...(start + footprint - 1)
    }
}
