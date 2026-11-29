import Foundation

public enum CodableRoundTrip {
    /// Sorted JSON paths that differ after a round trip. [] means lossless.
    public static func mismatches<T: Codable>(_ value: T) throws -> [String] {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let first = try encoder.encode(value)
        let decoded = try JSONDecoder().decode(T.self, from: first)
        let second = try encoder.encode(decoded)
        
        let firstObject = try JSONSerialization.jsonObject(with: first, options: [.fragmentsAllowed])
        let secondObject = try JSONSerialization.jsonObject(with: second, options: [.fragmentsAllowed])
        
        return diff(firstObject, secondObject).sorted()
    }
    
    public static func diff(_ a: Any?, _ b: Any?, path: String = "$") -> [String] {
        // Both are dictionaries
        if let aDict = a as? [String: Any], let bDict = b as? [String: Any] {
            var result: [String] = []
            let allKeys = Set(aDict.keys).union(bDict.keys).sorted()
            
            for key in allKeys {
                let aValue = aDict[key]
                let bValue = bDict[key]
                result.append(contentsOf: diff(aValue, bValue, path: "\(path).\(key)"))
            }
            
            return result
        }
        
        // Both are arrays
        if let aArray = a as? [Any], let bArray = b as? [Any] {
            if aArray.count != bArray.count {
                return [ "\(path)#count" ]
            }
            
            var result: [String] = []
            let minCount = min(aArray.count, bArray.count)
            
            for i in 0..<minCount {
                result.append(contentsOf: diff(aArray[i], bArray[i], path: "\(path)[\(i)]"))
            }
            
            return result
        }
        
        // One or both are nil
        if a == nil && b == nil {
            return []
        } else if a == nil || b == nil {
            return [ path ]
        }
        
        // Otherwise compare as leaves
        let aData: Data
        let bData: Data
        
        do {
            aData = try JSONSerialization.data(withJSONObject: a, options: [.sortedKeys, .fragmentsAllowed])
            bData = try JSONSerialization.data(withJSONObject: b, options: [.sortedKeys, .fragmentsAllowed])
        } catch {
            return [ path ]
        }
        
        return aData == bData ? [] : [ path ]
    }
}