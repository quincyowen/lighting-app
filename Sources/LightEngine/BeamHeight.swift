import Foundation

public enum BeamHeight {
    /// downAngle: degrees below horizontal (negative points up).
    public static func height(at distance: Double, fixtureHeight: Double, downAngle: Double) -> Double {
        return fixtureHeight - distance * tan(downAngle * .pi / 180)
    }
    
    public static func crossesEyes(fixtureHeight: Double, downAngle: Double, from: Double, to: Double, eyeMin: Double, eyeMax: Double) -> Bool {
        let a = min(from, to)
        let b = max(from, to)
        let h1 = height(at: a, fixtureHeight: fixtureHeight, downAngle: downAngle)
        let h2 = height(at: b, fixtureHeight: fixtureHeight, downAngle: downAngle)
        let lo = min(h1, h2)
        let hi = max(h1, h2)
        return lo <= eyeMax && hi >= eyeMin
    }
}