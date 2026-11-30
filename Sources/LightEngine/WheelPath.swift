import Foundation

public enum WheelPath {
    /// Slots visited from `from` to `to`, both included.
    public static func path(from: Int, to: Int, slots: Int, continuous: Bool) -> [Int] {
        // Handle invalid inputs
        if slots < 1 || from < 0 || to < 0 || from >= slots || to >= slots {
            return []
        }
        
        // Same slot
        if from == to {
            return [from]
        }
        
        // Linear wheel (not continuous)
        if !continuous {
            var result: [Int] = []
            let step = from <= to ? 1 : -1
            var current = from
            while current != to {
                result.append(current)
                current += step
            }
            result.append(to)
            return result
        }
        
        // Continuous wheel
        let fwd = (to - from + slots) % slots
        let back = slots - fwd
        
        if fwd <= back {
            // Go forward
            var result: [Int] = []
            var current = from
            while current != to {
                result.append(current)
                current = (current + 1) % slots
            }
            result.append(to)
            return result
        } else {
            // Go backward
            var result: [Int] = []
            var current = from
            while current != to {
                result.append(current)
                current = (current - 1 + slots) % slots
            }
            result.append(to)
            return result
        }
    }
    
    /// Slots passed on the way (path without its two ends).
    public static func passes(from: Int, to: Int, slots: Int, continuous: Bool) -> [Int] {
        let path = WheelPath.path(from: from, to: to, slots: slots, continuous: continuous)
        if path.count < 3 {
            return []
        }
        return Array(path[1..<path.count-1])
    }
}