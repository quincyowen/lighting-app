import Foundation

public struct Hysteresis {
    public let low: Double
    public let high: Double
    public private(set) var isOn: Bool
    
    public init(low: Double, high: Double, isOn: Bool = false) {
        self.low = low
        self.high = high
        self.isOn = isOn
    }
    
    public mutating func update(_ value: Double) -> Bool {
        if !isOn && value >= high {
            isOn = true
        } else if isOn && value <= low {
            isOn = false
        }
        return isOn
    }
}
