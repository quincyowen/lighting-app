import Foundation

public enum BatchRename {
    public static func names(pattern: String, start: Int, count: Int, pad: Int) -> [String] {
        var result: [String] = []
        
        for i in 0..<max(0, count) {
            let n = start + i
            let s = String(n)
            let paddedS = String(repeating: "0", count: max(0, pad - s.count)) + s
            
            if pattern.contains("#") {
                let name = pattern.replacingOccurrences(of: "#", with: paddedS)
                result.append(name)
            } else {
                result.append("\(pattern) \(paddedS)")
            }
        }
        
        return result
    }
}