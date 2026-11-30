import Foundation

public enum FileExtension {
    public static func ensure(_ name: String, ext: String) -> String {
        let e = ext.hasPrefix(".") ? String(ext.dropFirst()) : ext
        let n = name.trimmingCharacters(in: .whitespaces)
        let lowerN = n.lowercased()
        let lowerE = e.lowercased()
        
        if lowerN.isEmpty {
            return "Untitled." + e
        } else if lowerN.hasSuffix("." + lowerE) {
            return n
        } else {
            return n + "." + e
        }
    }
    
    public static func base(_ name: String) -> String {
        if let range = name.lastIndex(of: ".") {
            if range == name.startIndex {
                return name
            } else {
                return String(name.prefix(upTo: range))
            }
        } else {
            return name
        }
    }
}
