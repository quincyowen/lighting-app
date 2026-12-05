import Foundation

public enum PropertyKey: String, CaseIterable, Equatable {
    case dimmer = "D", color = "C", gobo = "G", position = "P", shutter = "S", zoom = "Z", focus = "F", misc = "M"
}

public enum PropertyKeys {
    /// The property for a typed key, case-insensitive ("d" and "D" both give .dimmer). Any other character gives nil.
    public static func key(for letter: Character) -> PropertyKey? {
        return PropertyKey(rawValue: String(letter).uppercased())
    }
    
    /// Which property a channel belongs to.
    public static func property(of channel: ChannelDef) -> PropertyKey {
        let a = channel.attribute.lowercased()
        
        if a.contains("shutter") || a.contains("strobe") {
            return .shutter
        } else if a.contains("zoom") {
            return .zoom
        } else if a.contains("focus") {
            return .focus
        } else {
            switch channel.kind {
            case .intensity:
                return .dimmer
            case .color:
                return .color
            case .gobo:
                return .gobo
            case .position:
                return .position
            default: // .beam, .control, .other
                return .misc
            }
        }
    }
    
    /// The mode's attribute names that belong to `key`, in channel order, without duplicates.
    public static func attributes(_ key: PropertyKey, in mode: FixtureMode) -> [String] {
        var result: [String] = []
        var seen = Set<String>()
        
        for channel in mode.channels {
            if property(of: channel) == key && !seen.contains(channel.attribute) {
                result.append(channel.attribute)
                seen.insert(channel.attribute)
            }
        }
        
        return result
    }
}