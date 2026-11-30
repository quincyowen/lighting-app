import Foundation

public struct GoProtect {
    public init(window: Double) {
        self.window = max(0, window)
        self.lastAccepted = -window
    }
    
    /// true when the press is accepted.
    public mutating func press(at time: Double) -> Bool {
        if time - lastAccepted >= window {
            lastAccepted = time
            return true
        }
        return false
    }
    
    private let window: Double
    private var lastAccepted: Double
}