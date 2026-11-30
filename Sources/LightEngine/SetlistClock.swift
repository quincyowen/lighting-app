import Foundation

public struct SetItem: Equatable {
    public var name: String
    public var duration: Double
    public init(name: String, duration: Double) {
        self.name = name
        self.duration = duration
    }
}

public enum SetlistClock {
    public static func starts(_ items: [SetItem]) -> [Double] {
        var result: [Double] = []
        var cumulative = 0.0
        
        for item in items {
            result.append(cumulative)
            cumulative += max(0, item.duration)
        }
        
        return result
    }
    
    public static func current(_ items: [SetItem], elapsed: Double) -> Int? {
        if elapsed < 0 {
            return nil
        }
        
        var totalDuration = 0.0
        
        for (index, item) in items.enumerated() {
            let duration = max(0, item.duration)
            totalDuration += duration
            
            if elapsed < totalDuration {
                // Check if this is a zero-length item
                if duration == 0 {
                    continue
                }
                return index
            }
        }
        
        return nil
    }
    
    public static func remaining(_ items: [SetItem], elapsed: Double) -> Double {
        guard let currentIndex = SetlistClock.current(items, elapsed: elapsed) else {
            return 0
        }
        
        let currentItem = items[currentIndex]
        let start = SetlistClock.starts(items)[currentIndex]
        let duration = max(0, currentItem.duration)
        
        return start + duration - elapsed
    }
    
    public static func overtime(_ items: [SetItem], elapsed: Double) -> Double {
        // Calculate the total duration by summing all durations (with negative durations treated as 0)
        var totalDuration = 0.0
        for item in items {
            totalDuration += max(0, item.duration)
        }
        return max(0, elapsed - totalDuration)
    }
}