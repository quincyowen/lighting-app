import Foundation

public enum HTTPMethodAllow {
    public static func normalized(_ method: String) -> String {
        return method.trimmingCharacters(in: .whitespaces).uppercased()
    }
    
    public static func isAllowed(_ method: String, allowed: [String]) -> Bool {
        let normalizedMethod = normalized(method)
        let normalizedAllowed = allowed.map { normalized($0) }
        
        if normalizedMethod == "OPTIONS" {
            return true
        }
        
        if normalizedMethod == "HEAD" && normalizedAllowed.contains("GET") {
            return true
        }
        
        return normalizedAllowed.contains(normalizedMethod)
    }
    
    public static func allowHeader(_ allowed: [String]) -> String {
        let normalizedAllowed = allowed.map { normalized($0) }
            .filter { !$0.isEmpty }
            .filter { $0 != "OPTIONS" }
        
        var methodsSet = Set(normalizedAllowed)
        
        if methodsSet.contains("GET") {
            methodsSet.insert("HEAD")
        }
        
        methodsSet.insert("OPTIONS")
        
        let sortedMethods = ["GET", "HEAD", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"]
            .filter { methodsSet.contains($0) }
            + methodsSet.filter { !sortedMethods.contains($0) }
            .sorted()
        
        return sortedMethods.joined(separator: ", ")
    }
}
