import Foundation

public enum NumberGrouping {
    public static func grouped(_ n: Int) -> String {
        let s = String(n)
        if s.hasPrefix("-") {
            let digits = String(s.dropFirst())
            let groupedDigits = digits.enumerated().compactMap { $0.offset % 3 == 0 && $0.offset != 0 ? "," + String($0.element) : String($0.element) }.joined()
            return "-" + groupedDigits
        } else {
            let groupedDigits = s.enumerated().compactMap { $0.offset % 3 == 0 && $0.offset != 0 ? "," + String($0.element) : String($0.element) }.joined()
            return groupedDigits
        }
    }
}
