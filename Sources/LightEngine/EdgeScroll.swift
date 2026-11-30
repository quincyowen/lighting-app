import Foundation

public enum EdgeScroll {
    /// Scroll speed (points per second) along one axis for a pointer at `position` in a view `length` long.
    public static func speed(position: Double, length: Double, zone: Double = 40, maxSpeed: Double = 600) -> Double {
        guard zone > 0 && length > 0 else {
            return 0
        }
        
        if position < zone {
            return -maxSpeed * min(1, (zone - position) / zone)
        } else if position > length - zone {
            return maxSpeed * min(1, (position - (length - zone)) / zone)
        } else {
            return 0
        }
    }
}