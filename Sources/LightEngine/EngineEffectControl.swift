import Foundation

extension Engine {
    @discardableResult public func startEffect(id: String, targets: [String], attribute: String, waveform: Effect.Waveform, speedHz: Double, size: Double, spread: Double = 0) -> [String]
    {
        let fixtures = resolveTargets(targets)
        let filteredFixtures = fixtures.filter { fixture in
            channels(of: fixture).contains { channel in
                channel.attribute == attribute
            }
        }
        
        let n = filteredFixtures.count
        var resultFixtures: [String] = []
        
        for (i, fixture) in filteredFixtures.enumerated() {
            let phase = n > 1 ? spread * Double(i) / Double(n) : 0
            let reducedPhase = phase - floor(phase)
            
            let clampedSpeedHz = max(0, speedHz)
            let clampedSize = min(max(0, size), 1)
            
            let effectId = "\(id).\(fixture)"
            let attributes = [FixtureAttribute(fixture: fixture, attribute: attribute)]
            
            setEffect(Effect(id: effectId, attributes: attributes, waveform: waveform, speedHz: clampedSpeedHz, size: clampedSize, phase: reducedPhase))
            resultFixtures.append(fixture)
        }
        
        return resultFixtures
    }
    
    @discardableResult public func stopEffect(id: String, targets: [String]) -> [String]
    {
        let fixtures = resolveTargets(targets)
        var resultFixtures: [String] = []
        
        for fixture in fixtures {
            let effectId = "\(id).\(fixture)"
            removeEffect(effectId)
            resultFixtures.append(fixture)
        }
        
        return resultFixtures
    }
}