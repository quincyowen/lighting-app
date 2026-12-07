import Foundation

public enum ShowDocumentType {
    public static let fileExtension: String = "lightshow"
    public static let legacyExtension: String = "json"
    public static let typeIdentifier: String = "app.lighting.console.show"
    public static let mimeType: String = "application/vnd.lighting-show+json"
    
    public static func pathExtension(_ path: String) -> String {
        let lastSlashIndex = path.lastIndex(of: "/")
        let fileName = lastSlashIndex != nil ? String(path[lastSlashIndex!..<path.endIndex]) : path
        // Remove the leading slash if present
        let cleanFileName = fileName.hasPrefix("/") ? String(fileName[fileName.index(after: fileName.startIndex)...]) : fileName
        let dotIndex = cleanFileName.firstIndex(of: ".")
        if let dotIndex = dotIndex, dotIndex != cleanFileName.startIndex {
            return String(cleanFileName[cleanFileName.index(after: dotIndex)...]).lowercased()
        }
        return ""
    }
    
    public static func isShowFile(_ path: String) -> Bool {
        return pathExtension(path) == fileExtension
    }
    
    public static func isLegacyShowFile(_ path: String) -> Bool {
        return pathExtension(path) == legacyExtension
    }
    
    public static func fileName(forTitle title: String) -> String {
        var t = title.trimmingCharacters(in: .whitespaces)
        t = t.replacingOccurrences(of: "/", with: "-")
        t = t.replacingOccurrences(of: ":", with: "-")
        if t.isEmpty {
            t = "Untitled"
        }
        return "\(t).\(fileExtension)"
    }
    
    public static func savePath(currentPath: String?) -> String? {
        guard let path = currentPath else {
            return nil
        }
        
        if isShowFile(path) {
            return path
        }
        
        if isLegacyShowFile(path) {
            let newPath = String(path.dropLast(4)) + fileExtension
            return newPath
        }
        
        return nil
    }
}