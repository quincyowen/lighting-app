import Foundation

public enum SnapshotPreset {
    public static func capture(levels: [FixtureAttribute: Double], fixtures: Set<String>, attributes: Set<String>?) -> [String: [String: Double]]
    {
        var out: [String: [String: Double]] = [:]
        for (key, v) in levels {
            if fixtures.contains(key.fixture) && (attributes == nil || attributes!.contains(key.attribute)) {
                out[key.fixture, default: [:]][key.attribute] = v
            }
        }
        return out
    }
    
    public static func apply(_ snapshot: [String: [String: Double]], to levels: inout [FixtureAttribute: Double])
    {
        for (fixture, values) in snapshot {
            for (attr, v) in values {
                levels[FixtureAttribute(fixture: fixture, attribute: attr)] = v
            }
        }
    }
}