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
        if currentState == "off" || currentState == "cooling" {
            onAt = time
            offAt = nil
        }
    }
    
    public mutating func lampOff(at time: Double) {
        let currentState = state(at: time)
        if currentState == "striking" || currentState == "on" {
            offAt = time
            onAt = nil
        }
    }
    
    /// "off", "striking", "on" or "cooling"
    public func state(at time: Double) -> String {
        if let onAt = onAt {
            if time - onAt >= strike {
                return "on"
            } else {
                return "striking"
            }
        } else if let offAt = offAt {
            if time - offAt < cooldown {
                return "cooling"
            } else {
                return "off"
            }
        } else {
            return "off"
        }
    }
}

var l = LampStrike(strike: 60, cooldown: 300)
print("Initial state:", l.state(at: 0))
l.lampOff(at: 1)
print("After lampOff(1):", l.state(at: 1))
l.lampOn(at: 10)
print("After lampOn(10) - onAt = 10:", l.state(at: 30))
print("After lampOn(10) - onAt = 10:", l.state(at: 70))
l.lampOff(at: 100)
print("After lampOff(100) - offAt = 100:", l.state(at: 200))
l.lampOn(at: 200)
print("After lampOn(200) ignored:", l.state(at: 200))
print("After lampOff(100):", l.state(at: 400))
l.lampOn(at: 400)
print("After lampOn(400) - onAt = 400:", l.state(at: 400))
