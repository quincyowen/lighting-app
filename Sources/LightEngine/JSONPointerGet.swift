import Foundation

public enum JSONPointerGet {
    public static func tokens(_ pointer: String) -> [String]? {
        if pointer.isEmpty {
            return []
        }
        
        guard pointer.hasPrefix("/") else {
            return nil
        }
        
        let tokens = pointer.dropFirst().components(separatedBy: "/")
        return tokens.map { token in
            token.replacingOccurrences(of: "~1", with: "/")
                .replacingOccurrences(of: "~0", with: "~")
        }
    }
    
    public static func value(in json: Any, pointer: String) -> Any? {
        guard let tokens = tokens(pointer) else {
            return nil
        }
        
        var current: Any? = json
        
        for token in tokens {
            if let dict = current as? [String: Any] {
                current = dict[token]
            } else if let array = current as? [Any] {
                guard let index = Int(token), index >= 0, index < array.count else {
                    return nil
                }
                current = array[index]
            } else {
                return nil
            }
        }
        
        return current
    }
}
