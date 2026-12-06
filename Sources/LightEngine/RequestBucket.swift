import Foundation

public struct RequestBucket {
    public let capacity: Double
    public let refillPerSecond: Double
    public private(set) var tokens: Double
    public private(set) var lastTime: Double?
    
    public init(capacity: Double, refillPerSecond: Double) {
        self.capacity = max(capacity, 0)
        self.refillPerSecond = max(refillPerSecond, 0)
        self.tokens = capacity
        self.lastTime = nil
    }
    
    private func refill(at time: Double) -> Double {
        if lastTime == nil || time <= lastTime! {
            return tokens
        }
        return min(capacity, tokens + (time - lastTime!) * refillPerSecond)
    }
    
    public mutating func allow(at time: Double, cost: Double = 1) -> Bool {
        let t = refill(at: time)
        lastTime = max(lastTime ?? time, time)
        if t >= cost {
            tokens = t - cost
            return true
        } else {
            tokens = t
            return false
        }
    }
    
    public func retryAfter(at time: Double, cost: Double = 1) -> Double {
        let t = refill(at: time)
        if t >= cost {
            return 0
        }
        if refillPerSecond == 0 || cost > capacity {
            return .infinity
        }
        return (cost - t) / refillPerSecond
    }
}