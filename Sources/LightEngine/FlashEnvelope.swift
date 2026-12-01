import Foundation

public struct FlashEnvelope {
    public var attack: Double
    public var decay: Double
    public var sustain: Double
    public var release: Double
    public init(attack: Double, decay: Double, sustain: Double, release: Double) {
        self.attack = attack
        self.decay = decay
        self.sustain = sustain
        self.release = release
    }
    
    /// Level 0...1 at t seconds after the button went down. releasedAt = when it went up (nil = still held).
    public func level(at t: Double, releasedAt: Double?) -> Double {
        let a = max(0, attack)
        let d = max(0, decay)
        let s = min(max(sustain, 0), 1)
        let r = max(0, release)
        
        func held(_ x: Double) -> Double {
            if x < 0 { return 0 }
            if x < a { return x / a }
            if x < a + d { return 1 - (1 - s) * (x - a) / d }
            return s
        }
        
        if releasedAt == nil || t < releasedAt! {
            return held(t)
        }
        
        let lv = held(releasedAt!)
        if r == 0 { return 0 }
        let e = t - releasedAt!
        if e >= r { return 0 }
        return lv * (1 - e / r)
    }
}