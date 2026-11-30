import Foundation

public struct LampStrike {
    private var strike: Double
    private var cooldown: Double
    private var onAt: Double?
    private var offAt: Double?
    
    public init(strike: Double, cooldown: Double) {
        self.strike = max(0, strike)
        self.cooldown = max(0, cooldown)
        self.onAt = nil
        self.offAt = nil
    }
    
    public mutating func lampOn(at time: Double) {
        let currentState = state(at: time)
        print("lampOn at \(time): current state is \(currentState)")
        if currentState == "off" {
            onAt = time
            offAt = nil
            print("lampOn: setting onAt = \(time)")
        } else {
            print("lampOn: ignoring because state is \(currentState)")
        }
    }
    
    public mutating func lampOff(at time: Double) {
        let currentState = state(at: time)
        print("lampOff at \(time): current state is \(currentState)")
        if currentState == "striking" || currentState == "on" {
            offAt = time
            onAt = nil
            print("lampOff: setting offAt = \(time), clearing onAt")
        } else {
            print("lampOff: ignoring because state is \(currentState)")
        }
    }
    
    /// "off", "striking", "on" or "cooling"
    public func state(at time: Double) -> String {
        // If lamp is currently on (in striking or on state)
        if let onAt = onAt {
            if time - onAt >= strike {
                return "on"
            } else {
                return "striking"
            }
        } 
        // If lamp is currently off (but cooling)
        else if let offAt = offAt {
            if time - offAt < cooldown {
                return "cooling"
            } else {
                return "off"
            }
        } 
        // Lamp is off and not cooling
        else {
            return "off"
        }
    }
}

// Replicate the exact test with debugging
print("=== Starting test ===")
var l = LampStrike(strike: 60, cooldown: 300)
print("Initial state:", l.state(at: 0))
l.lampOff(at: 1)
print("After lampOff(1):", l.state(at: 1))
l.lampOn(at: 10)
print("After lampOn(10) - onAt = 10:", l.state(at: 30))
print("After lampOn(10) - onAt = 10:", l.state(at: 70))
l.lampOff(at: 100)
print("After lampOff(100) - offAt = 100:")
print("  State at 200 (should be cooling):", l.state(at: 200))
l.lampOn(at: 200)
print("After lampOn(200) ignored:")
print("  State at 200 (should still be cooling):", l.state(at: 200))
print("  State at 400 (should be off):", l.state(at: 400))
l.lampOn(at: 400)
print("After lampOn(400) - onAt = 400:")
print("  State at 400 (should be striking):", l.state(at: 400))