import Foundation

public enum NumberGrouping {
    public static func grouped(_ n: Int) -> String {
        var digits = String(n)
        var sign = ""
        if digits.hasPrefix("-") { sign = "-"; digits.removeFirst() }
        var out = ""
        for (i, ch) in digits.reversed().enumerated() {
            if i > 0 && i % 3 == 0 { out.append(",") }
            out.append(ch)
        }
        return sign + String(out.reversed())
    }
}
