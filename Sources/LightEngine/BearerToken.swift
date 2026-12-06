import Foundation

public enum BearerToken {
    public static func extract(_ header: String?) -> String? {
        guard let header = header else {
            return nil
        }
        
        let trimmedHeader = header.trimmingCharacters(in: .whitespaces)
        
        guard trimmedHeader.count > 7, String(trimmedHeader.prefix(7)).lowercased() == "bearer " else {
            return nil
        }
        
        let token = String(trimmedHeader.dropFirst(7)).trimmingCharacters(in: .whitespaces)
        
        return token.isEmpty ? nil : token
    }
    
    public static func matches(_ header: String?, expected: String) -> Bool {
        guard !expected.isEmpty else {
            return false
        }
        
        return extract(header) == expected
    }
}
