import Foundation

public enum SendThrottle {
    public static func shouldSend(lastSent: Double?, now: Double, minInterval: Double, changed: Bool, keepAlive: Double) -> Bool {
        guard let lastSent = lastSent else {
            return true
        }
        
        let elapsed = now - lastSent
        
        if changed && elapsed >= minInterval {
            return true
        }
        
        if elapsed >= keepAlive {
            return true
        }
        
        return false
    }
}