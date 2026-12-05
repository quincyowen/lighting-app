import Foundation

public enum ShutterCapabilities {
    /// The shutter state a capability describes, or nil when it is not a shutter state.
    public static func state(of capability: CapabilityRange) -> ShutterMap.State? {
        let k = capability.kind.lowercased()
        let n = capability.name.lowercased()
        
        if k == "pulse" || n.contains("pulse") {
            return .pulse
        }
        if k == "strobe" || n.contains("strobe") {
            return .strobe
        }
        if k == "closed" || k == "close" || n.contains("closed") || n.contains("blackout") {
            return .closed
        }
        if k == "open" || n.contains("open") {
            return .open
        }
        
        return nil
    }
    
    /// One ShutterMap.Range per state, in capability order; a later capability with a state already seen is skipped.
    public static func ranges(_ capabilities: [CapabilityRange]) -> [ShutterMap.Range] {
        var result: [ShutterMap.Range] = []
        var seenStates: Set<ShutterMap.State> = []
        
        for cap in capabilities {
            if let state = state(of: cap), !seenStates.contains(state) {
                let low = min(cap.dmxFrom, cap.dmxTo)
                let high = max(cap.dmxFrom, cap.dmxTo)
                result.append(ShutterMap.Range(state: state, low: low, high: high))
                seenStates.insert(state)
            }
        }
        
        return result
    }
    
    /// The DMX value (0...255) for a state on the first channel of `mode` whose attribute contains "shutter" or "strobe" (lowercased), or nil.
    public static func dmx(_ state: ShutterMap.State, speed: Double, in mode: FixtureMode) -> Int? {
        for channel in mode.channels {
            if channel.attribute.lowercased().contains("shutter") || channel.attribute.lowercased().contains("strobe") {
                let ranges = ShutterCapabilities.ranges(channel.capabilities)
                return ShutterMap.value(state, speed: speed, ranges: ranges)
            }
        }
        
        return nil
    }
}