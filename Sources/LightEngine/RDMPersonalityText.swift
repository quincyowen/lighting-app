import Foundation

public enum RDMPersonalityText {
    public static func text(current: Int, count: Int, footprint: Int, description: String) -> String {
        guard current >= 1 && current <= count && count >= 1 else {
            return "--"
        }
        
        let descriptionTrimmed = description.trimmingCharacters(in: .whitespaces)
        var result = "\(current)/\(count)"
        
        if footprint >= 1 {
            result += " · \(footprint) ch"
        }
        
        if !descriptionTrimmed.isEmpty {
            result += " · \(descriptionTrimmed)"
        }
        
        return result
    }
}
