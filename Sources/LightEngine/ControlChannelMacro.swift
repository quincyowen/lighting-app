import Foundation

public struct ControlChannelMacro: Equatable {
    public struct Step: Equatable {
        public var value: UInt8
        public var hold: Double
        public init(value: UInt8, hold: Double) {
            self.value = value
            self.hold = hold
        }
    }
    public var steps: [Step]
    public var idle: UInt8
    public init(steps: [Step], idle: UInt8 = 0) {
        self.steps = steps
        self.idle = idle
    }
    public var duration: Double { 
        return steps.filter { $0.hold > 0 }.map { $0.hold }.reduce(0, +)
    }
    /// The value to send `elapsed` seconds after starting; nil before the start or once finished (then send `idle`).
    public func value(at elapsed: Double) -> UInt8? {
        if elapsed < 0 || elapsed >= duration {
            return nil
        }
        
        var accumulatedTime = 0.0
        for step in steps where step.hold > 0 {
            accumulatedTime += step.hold
            if elapsed < accumulatedTime {
                return step.value
            }
        }
        
        return nil
    }
    public static func hold(_ value: UInt8, seconds: Double = 5, idle: UInt8 = 0) -> ControlChannelMacro {
        return ControlChannelMacro(steps: [Step(value: value, hold: seconds)], idle: idle)
    }
}