import Foundation

public struct NDISourceList: Equatable {
    public var lastSeen: [String: Double]
    public var timeout: Double
    public init(timeout: Double) { self.lastSeen = [:]; self.timeout = timeout }
    public mutating func update(discovered: [String], at time: Double) {
        for name in discovered {
            lastSeen[name] = time
        }
    }
    public func available(at time: Double) -> [String] {
        return lastSeen.keys.filter { isAvailable($0, at: time) }.sorted()
    }
    public func isAvailable(_ name: String, at time: Double) -> Bool {
        guard let t = lastSeen[name] else { return false }
        return time - t <= timeout
    }
    public mutating func prune(at time: Double) {
        let toRemove = lastSeen.keys.filter { time - lastSeen[$0]! > timeout }
        for name in toRemove {
            lastSeen.removeValue(forKey: name)
        }
    }
}