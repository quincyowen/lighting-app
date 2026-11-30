import Foundation

public enum FeedbackDiff {
    public struct Change: Equatable {
        public let address: String
        public let value: Double
        public init(address: String, value: Double) {
            self.address = address
            self.value = value
        }
    }
    public static func changes(previous: [String: Double], current: [String: Double], epsilon: Double = 0.001) -> [Change] {
        var changes: [Change] = []
        
        // Check for new or changed values
        for (address, currentValue) in current {
            if let previousValue = previous[address] {
                // Value exists in both, check if it changed beyond epsilon
                if abs(currentValue - previousValue) > epsilon {
                    changes.append(Change(address: address, value: currentValue))
                }
            } else {
                // New value (not in previous)
                changes.append(Change(address: address, value: currentValue))
            }
        }
        
        // Check for removed values
        for (address, previousValue) in previous {
            if current[address] == nil && abs(previousValue) > epsilon {
                changes.append(Change(address: address, value: 0))
            }
        }
        
        // Sort by address
        return changes.sorted { $0.address < $1.address }
    }
}