import Foundation

public enum DecimalEntry {
    public static func parse(_ text: String) -> Double? {
        var t = text.trimmingCharacters(in: .whitespaces)
        if t.isEmpty { return nil }
        t = t.replacingOccurrences(of: ",", with: ".")
        let chars = Array(t)
        var dots = 0, digits = 0
        for i in 0..<chars.count {
            let c = chars[i]
            if c == "-" && i == 0 { continue }
            if c == "." { dots += 1; if dots > 1 { return nil }; continue }
            if c >= "0" && c <= "9" { digits += 1; continue }
            return nil
        }
        if digits == 0 { return nil }
        return Double(t)
    }
}
