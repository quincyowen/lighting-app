import Foundation

extension Engine {
    /// [selection attribute or nil, spin attribute or nil] for a fixture.
    public func goboAttributes(of fixture: String) -> [String?]
    {
        let channels = self.channels(of: fixture)
        var selection: String? = nil
        var spin: String? = nil
        
        for channel in channels {
            if channel.kind == .gobo {
                if spin == nil, channel.attribute.lowercased().contains("rot") || channel.attribute.lowercased().contains("spin") {
                    spin = channel.attribute
                } else if selection == nil {
                    selection = channel.attribute
                }
            }
        }
        
        return [selection, spin]
    }
    
    @discardableResult public func setGobo(targets: [String], slot: Double?, spin: Double?) -> [String]
    {
        var result: [String] = []
        
        for fixture in resolveTargets(targets) {
            let a = goboAttributes(of: fixture)
            var touched = false
            
            if let slot = slot, let selection = a[0] {
                let clampedSlot = min(max(slot, 0), 1)
                if trySetProgrammer(fixture: fixture, attribute: selection, value: clampedSlot) {
                    touched = true
                }
            }
            
            if let spin = spin, let rotation = a[1] {
                let clampedSpin = min(max(spin, 0), 1)
                if trySetProgrammer(fixture: fixture, attribute: rotation, value: clampedSpin) {
                    touched = true
                }
            }
            
            if touched {
                result.append(fixture)
            }
        }
        
        if !result.isEmpty {
            setProgrammerEnabled(true)
        }
        
        return result
    }
}