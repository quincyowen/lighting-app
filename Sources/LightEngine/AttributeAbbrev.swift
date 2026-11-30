import Foundation

public enum AttributeAbbrev {
    public static let table: [String: String] = ["dimmer": "Dim", "intensity": "Int", "pan": "Pan", "tilt": "Tlt", "red": "R", "green": "G", "blue": "B", "white": "W", "amber": "A", "zoom": "Zm", "focus": "Foc", "gobo": "Gob", "shutter": "Shut", "strobe": "Strb"]
    public static func abbrev(_ name: String) -> String {
        let t = name.trimmingCharacters(in: .whitespaces)
        if t.isEmpty { return "" }
        if t.lowercased().hasSuffix(" fine") {
            let base = String(t.dropLast(5)).trimmingCharacters(in: .whitespaces)
            return abbrev(base) + "f"
        }
        return table[t.lowercased()] ?? String(t.prefix(4))
    }
}
