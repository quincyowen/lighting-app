public enum SoloMath {
    public static func kill(active: Set<String>, pressed: String, scope: Set<String>) -> Set<String> {
        return (active.subtracting(scope) as Set<String>).union([pressed])
    }
    
    public static func swapMultipliers(active: Set<String>, held: String, exempt: Set<String>) -> [String: Double] {
        var result: [String: Double] = [:]
        
        // Add entries for all active IDs
        for id in active {
            if id == held {
                result[id] = 1.0
            } else if exempt.contains(id) {
                result[id] = 1.0
            } else {
                result[id] = 0.0
            }
        }
        
        // Add entry for the held ID (in case it's not in active)
        if !active.contains(held) {
            result[held] = 1.0
        }
        
        return result
    }
    
    public static func tempLevel(pressedAt: Double, releasedAt: Double?, now: Double, fadeIn: Double, fadeOut: Double) -> Double {
        // If now < pressedAt, return 0
        if now < pressedAt {
            return 0
        }
        
        // Calculate rise function
        func rise(at time: Double) -> Double {
            if fadeIn <= 0 {
                return 1
            }
            return min(1, (time - pressedAt) / fadeIn)
        }
        
        // If releasedAt is nil or now < releasedAt, return rise(now)
        if releasedAt == nil || now < releasedAt! {
            return rise(at: now)
        }
        
        // Otherwise, calculate from release
        let start = rise(at: releasedAt!)
        
        // If fadeOut <= 0, return 0
        if fadeOut <= 0 {
            return 0
        }
        
        // Return max(0, start * (1 - (now - releasedAt) / fadeOut))
        return max(0, start * (1 - (now - releasedAt!) / fadeOut))
    }
}