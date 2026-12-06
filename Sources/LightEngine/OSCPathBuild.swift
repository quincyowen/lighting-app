import Foundation

public enum OSCPathBuild {
    public static func join(_ parts: [String]) -> String {
        let cleanedParts = parts.map { part in
            // Trim whitespace
            var trimmed = part.trimmingCharacters(in: .whitespaces)
            // Trim leading and trailing "/" characters
            while trimmed.hasPrefix("/") {
                trimmed.removeFirst()
            }
            while trimmed.hasSuffix("/") {
                trimmed.removeLast()
            }
            // Replace illegal OSC characters with underscores
            let illegalChars = CharacterSet(charactersIn: " #*,?[]{}")
            return trimmed.components(separatedBy: illegalChars).joined(separator: "_")
        }.filter { !$0.isEmpty }
        
        return "/" + cleanedParts.joined(separator: "/")
    }
    
    public static func segments(_ path: String) -> [String] {
        return path.split(separator: "/").map(String.init)
    }
}