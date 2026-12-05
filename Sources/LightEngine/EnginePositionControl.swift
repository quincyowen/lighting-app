import Foundation

extension Engine {
    @discardableResult public func setPosition(targets: [String], pan: Double?, tilt: Double?, spread: Double = 0) -> [String]
    {
        let fixtures = resolveTargets(targets)
        let n = fixtures.count
        var applied: [String] = []
        
        for (i, fixture) in fixtures.enumerated() {
            let offset = n > 1 ? spread * (Double(i) / Double(n - 1) - 0.5) : 0
            
            var didSetPan = false
            if let pan = pan {
                let newPan = min(max(pan + offset, 0), 1)
                didSetPan = trySetProgrammer(fixture: fixture, attribute: "pan", value: newPan)
            }
            
            var didSetTilt = false
            if let tilt = tilt {
                let newTilt = min(max(tilt, 0), 1)
                didSetTilt = trySetProgrammer(fixture: fixture, attribute: "tilt", value: newTilt)
            }
            
            if didSetPan || didSetTilt {
                applied.append(fixture)
            }
        }
        
        if !applied.isEmpty {
            setProgrammerEnabled(true)
        }
        
        return applied
    }
}