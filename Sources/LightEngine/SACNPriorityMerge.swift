import Foundation

public enum SACNPriorityMerge {
    public struct Source: Equatable {
        public var levels: [UInt8]
        public var priority: Int
        public var slotPriorities: [UInt8]?
        public init(levels: [UInt8], priority: Int, slotPriorities: [UInt8]? = nil)
        {
            self.levels = levels
            self.priority = priority
            self.slotPriorities = slotPriorities
        }
    }
    
    public static func merge(_ sources: [Source], slots: Int = 512) -> [UInt8] {
        let actualSlots = max(0, slots)
        var result: [UInt8] = Array(repeating: 0, count: actualSlots)
        
        for slot in 0..<actualSlots {
            var highestPriority = -1
            var highestLevel = UInt8(0)
            var hasSource = false
            
            for source in sources {
                // Get level for this slot
                let level = slot < source.levels.count ? source.levels[slot] : 0
                
                // Check if source participates in this slot
                var participates = true
                var priority = source.priority
                
                if let slotPriorities = source.slotPriorities {
                    // Check if slotPriority exists for this slot
                    let slotPriority = slot < slotPriorities.count ? slotPriorities[slot] : 0
                    
                    // If slotPriority is 0, source does not participate in this slot
                    if slotPriority == 0 {
                        participates = false
                    } else {
                        // Use the slot priority (clamped to 200)
                        priority = min(Int(slotPriority), 200)
                    }
                } else {
                    // No per-slot priorities, use the source priority clamped to 0...200
                    priority = max(0, min(priority, 200))
                }
                
                if participates && level > 0 {
                    hasSource = true
                    
                    // If this is a higher priority than current highest, or if same priority but higher level
                    if priority > highestPriority || (priority == highestPriority && level > highestLevel) {
                        highestPriority = priority
                        highestLevel = level
                    }
                }
            }
            
            // Set the result for this slot
            if hasSource {
                result[slot] = highestLevel
            } else {
                result[slot] = 0
            }
        }
        
        return result
    }
}