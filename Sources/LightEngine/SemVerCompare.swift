import Foundation

public enum SemVerCompare {
    public static func parts(_ version: String) -> [Int]? {
        var t = version.trimmingCharacters(in: .whitespaces)
        
        if t.hasPrefix("v") || t.hasPrefix("V") {
            t.removeFirst()
        }
        
        if let i = t.firstIndex(where: { $0 == "-" || $0 == "+" }) {
            t = String(t[..<i])
        }
        
        let parts = t.split(separator: ".")
        var versionParts: [Int] = []
        
        for part in parts {
            guard let v = Int(part), v >= 0 else {
                return nil
            }
            versionParts.append(v)
        }
        
        return versionParts.isEmpty ? nil : versionParts
    }
    
    public static func compare(_ a: String, _ b: String) -> Int? {
        guard let partsA = parts(a), let partsB = parts(b) else {
            return nil
        }
        
        let maxLength = max(partsA.count, partsB.count)
        let paddedA = partsA + Array(repeating: 0, count: maxLength - partsA.count)
        let paddedB = partsB + Array(repeating: 0, count: maxLength - partsB.count)
        
        for i in 0..<maxLength {
            if paddedA[i] < paddedB[i] {
                return -1
            } else if paddedA[i] > paddedB[i] {
                return 1
            }
        }
        
        return 0
    }
}
