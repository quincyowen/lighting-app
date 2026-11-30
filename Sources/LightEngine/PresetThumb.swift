import Foundation

public enum PresetThumb {
    /// "color", "position", "gobo", "dimmer", "empty" or "other".
    public static func kind(_ values: [String: Double]) -> String {
        let lowercasedKeys = values.keys.map { $0.lowercased() }
        
        // Check for colour keys
        let colourKeys = ["red", "green", "blue", "cyan", "magenta", "yellow", "hue"]
        if lowercasedKeys.contains(where: { colourKeys.contains($0) }) {
            return "color"
        }
        
        // Check for pan or tilt
        if lowercasedKeys.contains("pan") || lowercasedKeys.contains("tilt") {
            return "position"
        }
        
        // Check for gobo keys
        if lowercasedKeys.contains(where: { $0.contains("gobo") }) {
            return "gobo"
        }
        
        // Check for dimmer or intensity
        if lowercasedKeys.contains("dimmer") || lowercasedKeys.contains("intensity") {
            return "dimmer"
        }
        
        // No keys
        if values.isEmpty {
            return "empty"
        }
        
        // Everything else
        return "other"
    }
    
    /// "#RRGGBB" swatch, or nil when the preset has no colour values.
    public static func swatch(_ values: [String: Double]) -> String? {
        let lowercasedValues = values.mapKeys { $0.lowercased() }
        
        // Check for RGB keys
        let red = lowercasedValues["red"] ?? 0
        let green = lowercasedValues["green"] ?? 0
        let blue = lowercasedValues["blue"] ?? 0
        
        var r: Double
        var g: Double
        var b: Double
        
        if red != 0 || green != 0 || blue != 0 {
            // RGB values present
            r = red
            g = green
            b = blue
        } else {
            // Check for CMY keys
            let cyan = lowercasedValues["cyan"] ?? 0
            let magenta = lowercasedValues["magenta"] ?? 0
            let yellow = lowercasedValues["yellow"] ?? 0
            
            if cyan != 0 || magenta != 0 || yellow != 0 {
                // CMY values present, convert to RGB
                r = 1 - cyan
                g = 1 - magenta
                b = 1 - yellow
            } else {
                // No colour values found
                return nil
            }
        }
        
        // Clamp values to 0...1
        r = max(0, min(1, r))
        g = max(0, min(1, g))
        b = max(0, min(1, b))
        
        // Apply dimmer if present
        let dimmer = lowercasedValues["dimmer"] ?? 1
        let clampedDimmer = max(0, min(1, dimmer))
        
        r *= clampedDimmer
        g *= clampedDimmer
        b *= clampedDimmer
        
        // Convert to hex
        let rInt = Int((r * 255).rounded())
        let gInt = Int((g * 255).rounded())
        let bInt = Int((b * 255).rounded())
        
        return String(format: "#%02X%02X%02X", rInt, gInt, bInt)
    }
    
    /// [x, y] for a dot in a unit square (y grows downwards), or nil without pan and tilt.
    public static func dot(_ values: [String: Double]) -> [Double]? {
        let lowercasedValues = values.mapKeys { $0.lowercased() }
        
        // Check if we have pan or tilt
        guard lowercasedValues["pan"] != nil || lowercasedValues["tilt"] != nil else {
            return nil
        }
        
        // Get pan and tilt values (default to 0.5 if not present)
        let pan = lowercasedValues["pan"] ?? 0.5
        let tilt = lowercasedValues["tilt"] ?? 0.5
        
        // Return [x, y] where y grows downwards
        return [pan, 1 - tilt]
    }
}

// Extension to map dictionary keys
extension Dictionary {
    func mapKeys<T>(_ transform: (Key) -> T) -> [T: Value] {
        var result: [T: Value] = [:]
        for (key, value) in self {
            result[transform(key)] = value
        }
        return result
    }
}