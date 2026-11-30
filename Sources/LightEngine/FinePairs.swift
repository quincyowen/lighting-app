import Foundation

public enum FinePairs {
    /// lowercased, \"_\" and \"-\" become spaces, runs of spaces collapse to one, trimmed.
    public static func canonical(_ name: String) -> String {
        return name
            .lowercased()
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .components(separatedBy: CharacterSet.whitespaces)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
    
    /// fine channel index → coarse channel index.
    public static func pairs(_ names: [String]) -> [Int: Int] {
        let canonicalNames = names.map(canonical)
        var result: [Int: Int] = [:]
        
        for i in canonicalNames.indices {
            let name = canonicalNames[i]
            if name.hasSuffix(" fine") && name.count > 5 {
                let base = String(name.dropLast(5))
                // Find the first index with matching base name that isn't i
                if let j = canonicalNames.firstIndex(where: { $0 == base && $0 != name }) {
                    result[i] = j
                }
            }
        }
        
        return result
    }
}