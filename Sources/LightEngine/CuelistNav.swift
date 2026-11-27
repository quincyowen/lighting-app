public enum CuelistEnd: Equatable { case stop, loop }

public enum CuelistNav {
    public static func next(current: Int?, count: Int, skipped: Set<Int>, end: CuelistEnd) -> Int?
    {
        guard let current = current else {
            return restart(count: count, skipped: skipped)
        }
        
        // Find the first usable index greater than current
        for i in (current + 1)..<count {
            if !skipped.contains(i) {
                return i
            }
        }
        
        // If we reached the end, handle according to end policy
        switch end {
        case .stop:
            return nil
        case .loop:
            return restart(count: count, skipped: skipped)
        }
    }
    
    public static func previous(current: Int?, count: Int, skipped: Set<Int>, end: CuelistEnd) -> Int?
    {
        guard let current = current else {
            return nil
        }
        
        // Find the last usable index smaller than current
        for i in stride(from: current - 1, through: 0, by: -1) {
            if !skipped.contains(i) {
                return i
            }
        }
        
        // If we reached the beginning, handle according to end policy
        switch end {
        case .stop:
            return current
        case .loop:
            // Find the last usable index in the list
            for i in stride(from: count - 1, through: 0, by: -1) {
                if !skipped.contains(i) {
                    return i
                }
            }
            return nil
        }
    }
    
    public static func restart(count: Int, skipped: Set<Int>) -> Int?
    {
        // Find the first usable index from 0
        for i in 0..<count {
            if !skipped.contains(i) {
                return i
            }
        }
        return nil
    }
}