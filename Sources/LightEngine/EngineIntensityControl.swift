import Foundation

extension Engine {
    @discardableResult public func setIntensity(targets: [String], level: Double) -> [String] {
        let value = min(max(level, 0), 1)
        let resolvedTargets = resolveTargets(targets)
        var succeededFixtures: [String] = []
        
        for fixture in resolvedTargets {
            if trySetProgrammer(fixture: fixture, attribute: "dimmer", value: value) {
                succeededFixtures.append(fixture)
            }
        }
        
        if !succeededFixtures.isEmpty {
            setProgrammerEnabled(true)
        }
        
        return succeededFixtures
    }
}