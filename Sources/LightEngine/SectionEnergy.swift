import Foundation

public enum SectionEnergy {
    /// Typical energy 0...1 for a section label such as "Verse 2" or "Pre-Chorus".
    public static func guess(_ label: String) -> Double {
        let name = label.lowercased()
        
        if name.contains("pre") && name.contains("chorus") {
            return 0.65
        } else if name.contains("chorus") || name.contains("hook") {
            return 0.9
        } else if name.contains("bridge") {
            return 0.75
        } else if name.contains("verse") {
            return 0.45
        } else if name.contains("intro") {
            return 0.3
        } else if name.contains("outro") || name.contains("ending") || name.contains("tag") {
            return 0.35
        } else if name.contains("instrumental") || name.contains("interlude") {
            return 0.55
        } else if name.contains("prayer") || name.contains("spoken") || name.contains("quiet") {
            return 0.15
        } else {
            return 0.5
        }
    }
    
    /// guess for each label, same order.
    public static func guesses(_ labels: [String]) -> [Double] {
        return labels.map { guess($0) }
    }
}
