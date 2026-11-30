import Foundation

public struct ClickCounter {
    public var interval: Double
    public var maxDistance: Double
    
    private var lastClickTime: Double = -1
    private var lastClickX: Double = 0
    private var lastClickY: Double = 0
    private var currentCount: Int = 0
    
    public init(interval: Double = 0.4, maxDistance: Double = 4) {
        self.interval = interval
        self.maxDistance = maxDistance
    }
    
    /// Register a click; returns the click number in the current run (1 single, 2 double, 3 triple...).
    public mutating func click(at time: Double, x: Double, y: Double) -> Int {
        let timeDiff = time - lastClickTime
        
        // Check if this click is within the time and distance thresholds
        if timeDiff <= interval {
            let dx = x - lastClickX
            let dy = y - lastClickY
            let distance = sqrt(dx * dx + dy * dy)
            
            if distance <= maxDistance {
                currentCount += 1
            } else {
                currentCount = 1
            }
        } else {
            currentCount = 1
        }
        
        // Update last click information
        lastClickTime = time
        lastClickX = x
        lastClickY = y
        
        return currentCount
    }
    
    public mutating func reset() {
        lastClickTime = -1
        currentCount = 0
    }
}