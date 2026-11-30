import Foundation

public enum AttributeAbbrev {
    public static let table: [String: String] = [
        "dimmer": "Dim",
        "intensity": "Int",
        "pan": "Pan",
        "tilt": "Tlt",
        "red": "R",
        "green": "G",
        "blue": "B",
        "white": "W",
        "amber": "A",
        "zoom": "Zm",
        "focus": "Foc",
        "gobo": "Gob",
        "shutter": "Shut",
        "strobe": "Strb"
    ]
    
    public static func abbrev(_ name: String) -> String {
        let t = name.trimmingCharacters(in: .whitespaces)
        if t.isEmpty {
            return ""
        }
        
        let lowercased = t.lowercased()
        if lowercased.hasSuffix(" fine") {
            let base = lowercased.dropLast(5).trimmingCharacters(in: .whitespaces)
            return abbrev(String(base)) + "f"
        }
        
        if let abbreviation = table[lowercased] {
            return abbreviation
        }
        
        return String(lowercased.prefix(4)).capitalized
    }
}
