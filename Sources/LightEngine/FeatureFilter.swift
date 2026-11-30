import Foundation

public enum FeatureFilter {
    public static func group(of attribute: String) -> String {
        let a = attribute.lowercased()
        
        if a.contains("dim") || a == "intensity" {
            return "dimmer"
        } else if a.hasPrefix("pan") || a.hasPrefix("tilt") {
            return "position"
        } else if a.contains("gobo") {
            return "gobo"
        } else if ["red", "green", "blue", "white", "amber", "uv", "lime", "cyan", "magenta", "yellow", "cto", "ctb", "hue", "saturation"].contains(a) || a.contains("color") {
            return "color"
        } else if a.contains("shutter") || a.contains("strobe") || a.contains("iris") || a.contains("frost") || a.contains("prism") {
            return "beam"
        } else if a.contains("focus") || a.contains("zoom") {
            return "focus"
        } else {
            return "control"
        }
    }
    
    public static func filtered(_ values: [String: Double], keep: Set<String>) -> [String: Double] {
        return values.filter { key, _ in
            let group = FeatureFilter.group(of: key)
            return keep.contains { $0.lowercased() == group }
        }
    }
}