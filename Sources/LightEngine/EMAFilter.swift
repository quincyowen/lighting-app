import Foundation

public struct EMAFilter {
    public let timeConstant: Double
    public private(set) var value: Double?
    
    public init(timeConstant: Double) {
        self.timeConstant = timeConstant
        self.value = nil
    }
    
    public mutating func feed(_ input: Double, dt: Double) -> Double {
        if value == nil {
            value = input
            return input
        }
        
        if timeConstant <= 0 {
            value = input
            return input
        }
        
        let alpha = dt > 0 ? 1 - exp(-dt / timeConstant) : 0
        value = value! + alpha * (input - value!)
        return value!
    }
    
    public mutating func reset() {
        value = nil
    }
}
