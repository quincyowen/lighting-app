import Foundation

public enum OSCArgLog {
    public static func argText(_ value: Any) -> String {
        switch value {
        case let v as Bool:
            return v ? "T" : "F"
        case let v as Int:
            return "i:\(v)"
        case let v as Float:
            return "f:" + String(format: "%.3f", Double(v))
        case let v as Double:
            return "d:" + String(format: "%.3f", v)
        case let v as String:
            var result = "\""
            // Replace quotes and newlines
            var escaped = v.replacingOccurrences(of: "\"", with: "\\\"")
            escaped = escaped.replacingOccurrences(of: "\n", with: "\\n")
            
            if escaped.count > 32 {
                result += String(escaped.prefix(32)) + "…"
            } else {
                result += escaped
            }
            result += "\""
            return "s:" + result
        case let v as [UInt8]:
            return "b:\(v.count)B"
        default:
            return "?"
        }
    }
    
    public static func line(address: String, args: [Any], maxArgs: Int) -> String {
        let maxShown = max(maxArgs, 0)
        let shownCount = min(args.count, maxShown)
        let shownArgs = Array(args[0..<shownCount])
        
        let argTexts = shownArgs.map { argText($0) }
        let argsString = argTexts.joined(separator: " ")
        
        var result = address
        if !argsString.isEmpty {
            result += " " + argsString
        }
        
        let remainingCount = args.count - shownCount
        if remainingCount > 0 {
            result += " +" + String(remainingCount)
        }
        
        return result
    }
}