import Foundation

public enum TrigPattern {
    public static func steps(_ pattern: String) -> [Bool] {
        return pattern.compactMap { char in
            switch char {
            case "x", "X": return true
            case " ", "|": return nil // ignore these characters
            default: return false
            }
        }
    }
    
    /// Time in beats of step `index` (4 steps per beat).
    public static func stepTime(_ index: Int, swing: Double) -> Double {
        let swingClamped = max(0, min(1, swing))
        let baseTime = Double(index) * 0.25
        let swingOffset = swingClamped * 0.125 * Double(index % 2)
        return baseTime + swingOffset
    }
    
    /// Pattern indices of active steps with time in [from, to), looping the pattern, in time order.
    public static func hits(_ pattern: String, from: Double, to: Double, swing: Double) -> [Int] {
        let stepArray = steps(pattern)
        let n = stepArray.count
        if n == 0 || !from.isFinite || !to.isFinite || to <= from {
            return []
        }
        
        let L = Double(n) * 0.25 // pattern length in beats
        var result: [Int] = []
        
        let startCycle = Int(floor(from / L)) - 1
        let endCycle = Int(floor(to / L))
        
        for c in startCycle...endCycle {
            for i in 0..<n {
                if stepArray[i] {
                    let t = Double(c) * L + stepTime(i, swing: swing)
                    if from <= t && t < to {
                        result.append(i)
                    }
                }
            }
        }
        
        return result
    }
}