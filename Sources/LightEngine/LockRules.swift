import Foundation

public enum LockRules {
    public static func canTrigger(appLocked: Bool, requiresUnlocked: Bool) -> Bool {
        !(appLocked && requiresUnlocked)
    }
    
    public static func canEdit(appLocked: Bool) -> Bool {
        !appLocked
    }
    
    public static func isValidPIN(_ pin: String) -> Bool {
        let count = pin.count
        guard count >= 4 && count <= 8 else {
            return false
        }
        
        for char in pin {
            if !"0123456789".contains(char) {
                return false
            }
        }
        
        return true
    }
    
    public static func pinMatches(_ entered: String, _ stored: String) -> Bool {
        if stored.isEmpty {
            return false
        }
        
        let a = Array(entered.utf8)
        let b = Array(stored.utf8)
        
        if a.count != b.count {
            return false
        }
        
        var diff: UInt8 = 0
        for i in 0..<a.count {
            diff |= a[i] ^ b[i]
        }
        
        return diff == 0
    }
}