import Foundation

public enum FixtureLabelText {
    public static func text(name: String, typeName: String, universe: Int, address: Int) -> String {
        let n = name.trimmingCharacters(in: .whitespaces)
        let addr = String(format: "%03d", max(address, 0))
        let patch = "U\(universe).\(addr)"
        
        if n.isEmpty {
            return "\(typeName) \(patch)"
        } else {
            return "\(n) (\(typeName)) \(patch)"
        }
    }
}