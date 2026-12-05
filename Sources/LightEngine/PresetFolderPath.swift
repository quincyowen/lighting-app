import Foundation

public enum PresetFolderPath {
    public static func split(_ path: String) -> [String] {
        return path.split(separator: "/")
            .map { String($0).trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
    
    public static func join(_ parts: [String]) -> String {
        return parts.map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: "/")
    }
    
    public static func normalize(_ path: String) -> String {
        return join(split(path))
    }
    
    public static func parent(_ path: String) -> String? {
        let parts = split(path)
        if parts.count <= 1 {
            return nil
        }
        return join(Array(parts.dropLast()))
    }
    
    public static func depth(_ path: String) -> Int {
        return split(path).count
    }
    
    public static func isInside(_ path: String, folder: String) -> Bool {
        let pathParts = split(path)
        let folderParts = split(folder)
        
        // An empty folder contains everything
        if folderParts.isEmpty {
            return true
        }
        
        // Check if folderParts is a prefix of pathParts
        if pathParts.count < folderParts.count {
            return false
        }
        
        for (i, part) in folderParts.enumerated() {
            if pathParts[i] != part {
                return false
            }
        }
        
        return true
    }
}