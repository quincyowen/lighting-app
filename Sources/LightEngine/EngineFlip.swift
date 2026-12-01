import Foundation

extension Engine {
    /// Flips one fixture's pan/tilt into the programmer. false (and no change) when the flip would leave the pan range.
    @discardableResult
    public func flipPosition(fixture: String, panRange: Double = 540, tiltRange: Double = 270) throws -> Bool {
        let p = value(fixture: fixture, attribute: "pan") ?? 0.5
        let t = value(fixture: fixture, attribute: "tilt") ?? 0.5
        
        let pd = PositionFlip.degrees(normalized: p, range: panRange)
        let td = PositionFlip.degrees(normalized: t, range: tiltRange)
        
        guard let f = PositionFlip.flip(pan: pd, tilt: td, panRange: panRange) else {
            return false
        }
        
        try setProgrammer(fixture: fixture, attribute: "pan", value: PositionFlip.normalized(degrees: f[0], range: panRange))
        try setProgrammer(fixture: fixture, attribute: "tilt", value: PositionFlip.normalized(degrees: f[1], range: tiltRange))
        setProgrammerEnabled(true)
        
        return true
    }
}
