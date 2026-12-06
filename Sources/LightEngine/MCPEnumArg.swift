import Foundation

public enum MCPEnumArg {
    public static func parse(_ value: Any?, allowed: [String]) -> String? {
        guard let value = value as? String else {
            return nil
        }
        
        let t = value.trimmingCharacters(in: .whitespacesAndNewlines)
                      .lowercased()
                      .replacingOccurrences(of: "-", with: "")
                      .replacingOccurrences(of: "_", with: "")
        
        for allowedWord in allowed {
            let normalizedAllowedWord = allowedWord.trimmingCharacters(in: .whitespacesAndNewlines)
                                                  .lowercased()
                                                  .replacingOccurrences(of: "-", with: "")
                                                  .replacingOccurrences(of: "_", with: "")
            if t == normalizedAllowedWord {
                return allowedWord
            }
        }
        
        return nil
    }
}
