import Foundation

public enum NumberGrouping {
    public static func grouped(_ n: Int) -> String {
        let s = String(n)
        if s.hasPrefix("-") {
            let digits = String(s.dropFirst())
            let groupedDigits = digits.reversed().chunked(into: 3).joined(separator: ",")
            return "-" + groupedDigits.reversed()
        } else {
            let groupedDigits = s.reversed().chunked(into: 3).joined(separator: ",")
            return groupedDigits.reversed()
        }
    }
}
