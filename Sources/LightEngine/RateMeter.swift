import Foundation

public struct RateMeter {
    private var times: [Double] = []
    private let window: Double
    
    public init(window: Double) {
        self.window = max(0.001, window)
    }
    
    public mutating func record(at time: Double) {
        times.append(time)
        // Remove old times that are outside the window
        let cutoffTime = time - window
        times.removeAll { $0 <= cutoffTime }
        
        // Keep at most 10,000 newest times
        if times.count > 10_000 {
            times.removeFirst(times.count - 10_000)
        }
    }
    
    /// Events per second over (now - window, now].
    public func rate(now: Double) -> Double {
        let cutoffTime = now - window
        let count = times.filter { cutoffTime < $0 && $0 <= now }.count
        return Double(count) / window
    }
}