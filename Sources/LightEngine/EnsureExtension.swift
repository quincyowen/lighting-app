import Foundation

public enum EnsureExtension {
    public static func ensure(_ name: String, ext: String) -> String {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let lowercasedName = trimmedName.lowercased()
        let lowercasedExt = ext.lowercased()
        
        if lowercasedName.isEmpty {
            return "untitled.\(ext)"
        }
        
        if lowercasedName.hasSuffix(".\(lowercasedExt)") {
            return trimmedName
        } else {
            return "\(trimmedName).\(ext)"
        }
    }
}
