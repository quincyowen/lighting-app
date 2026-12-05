import Foundation

extension Engine {
    public func hazeFixtures() -> [String] {
        return show.fixtures.compactMap { fixture in
            // Check if fixture purpose contains "haze" or "fog"
            let purposeLowercased = fixture.purpose?.lowercased() ?? ""
            if purposeLowercased.contains("haze") || purposeLowercased.contains("fog") {
                return fixture.id
            }
            
            // Check fixture type for "haze" or "fog"
            guard let type = show.fixtureTypes.first(where: { $0.id == fixture.typeID }) else {
                return nil
            }
            
            let typeLowercased = type.name.lowercased()
            if typeLowercased.contains("haze") || typeLowercased.contains("fog") {
                return fixture.id
            }
            
            return nil
        }
    }
    
    @discardableResult public func setHaze(level: Double, fan: Double? = nil) -> [String] {
        let out = min(max(level, 0), 1)
        let fanValue = fan != nil ? min(max(fan!, 0), 1) : (out > 0 ? max(out, 0.25) : 0)
        
        var successIds: [String] = []
        
        for fixtureId in hazeFixtures() {
            if trySetProgrammer(fixture: fixtureId, attribute: "dimmer", value: out) {
                trySetProgrammer(fixture: fixtureId, attribute: "fan", value: fanValue)
                successIds.append(fixtureId)
            }
        }
        
        if !successIds.isEmpty {
            setProgrammerEnabled(true)
        }
        
        return successIds
    }
}