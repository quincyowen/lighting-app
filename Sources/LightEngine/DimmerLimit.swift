import Foundation

public enum DimmerLimit {
    public static func scaled(_ value: Double, limit: Double) -> Double {
        let clampedValue = max(0, min(1, value))
        let clampedLimit = max(0, min(1, limit))
        return clampedValue * clampedLimit
    }
    
    public static func clipped(_ value: Double, limit: Double) -> Double {
        let clampedValue = max(0, min(1, value))
        let clampedLimit = max(0, min(1, limit))
        return min(clampedValue, clampedLimit)
    }
    
    /// Lowest of the fixture's own limit and the limits of every group that contains it (missing limits count as 1).
    public static func effectiveLimit(fixture: String, own: [String: Double], groups: [String: [String]], groupLimits: [String: Double]) -> Double {
        var l = own[fixture] ?? 1
        for (group, members) in groups {
            if members.contains(fixture) {
                let groupLimit = groupLimits[group] ?? 1
                l = min(l, groupLimit)
            }
        }
        return max(0, min(1, l))
    }
}