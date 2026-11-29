import Foundation

public enum MultiPatch {
    /// Extras (1-based start addresses) that cannot be used, in the order given.
    public static func conflicts(primary: Int, footprint: Int, extras: [Int], slots: Int = 512) -> [Int] {
        guard footprint > 0 else { return [] }
        
        var conflicting: [Int] = []
        var usedRanges: [[Int]] = []
        
        for extra in extras {
            // Check if extra is out of bounds
            guard extra >= 1 && extra + footprint - 1 <= slots else {
                conflicting.append(extra)
                continue
            }
            
            // Check overlap with primary range
            let primaryRange = [primary, primary + footprint - 1]
            let extraRange = [extra, extra + footprint - 1]
            
            let overlapsPrimary = !(extraRange[1] < primaryRange[0] || primaryRange[1] < extraRange[0])
            
            // Check overlap with previously accepted extras
            var overlapsUsed = false
            for usedRange in usedRanges {
                if !(extraRange[1] < usedRange[0] || usedRange[1] < extraRange[0]) {
                    overlapsUsed = true
                    break
                }
            }
            
            if overlapsPrimary || overlapsUsed {
                conflicting.append(extra)
            } else {
                usedRanges.append(extraRange)
            }
        }
        
        return conflicting
    }
    
    /// Copies buffer[primary-1 ..< primary-1+footprint] to every usable extra.
    public static func apply(_ buffer: inout [UInt8], primary: Int, footprint: Int, extras: [Int]) {
        guard footprint > 0 else { return }
        
        // Check if primary range fits in buffer
        guard primary >= 1 && primary + footprint - 1 <= buffer.count else { return }
        
        let conflicts = MultiPatch.conflicts(primary: primary, footprint: footprint, extras: extras, slots: buffer.count)
        
        // Create snapshot of primary data
        let snapshot = Array(buffer[primary-1..<primary-1+footprint])
        
        // Apply to each extra that is not in conflicts
        for extra in extras {
            // Skip if extra is conflicting or out of bounds
            guard !conflicts.contains(extra) && extra >= 1 && extra + footprint - 1 <= buffer.count else { continue }
            
            // Copy snapshot to extra range
            for i in 0..<footprint {
                buffer[extra-1+i] = snapshot[i]
            }
        }
    }
}