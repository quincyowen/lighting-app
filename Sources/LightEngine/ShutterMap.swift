import Foundation

public enum ShutterMap {
    public enum State: String, CaseIterable { case closed, open, strobe, pulse }
    public struct Range: Equatable {
        public let state: State
        public let low: Int
        public let high: Int
        public init(state: State, low: Int, high: Int) {
            self.state = state
            self.low = low
            self.high = high
        }
    }
    /// DMX value for a shutter state. speed (0...1) is used only for strobe and pulse.
    public static func value(_ state: State, speed: Double, ranges: [Range]) -> Int? {
        guard let range = ranges.first(where: { $0.state == state }) else {
            return nil
        }
        
        switch state {
        case .closed, .open:
            return range.low
        case .strobe, .pulse:
            let s = max(0, min(1, speed))
            let value = range.low + Int((Double(range.high - range.low) * s).rounded())
            return value
        }
    }
    /// Which state a DMX value belongs to.
    public static func state(forValue value: Int, ranges: [Range]) -> State? {
        for range in ranges {
            if range.low <= value && value <= range.high {
                return range.state
            }
        }
        return nil
    }
}