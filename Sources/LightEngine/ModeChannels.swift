import Foundation

public enum ModeChannels {
    public static func count(_ modeName: String) -> Int? {
        let chars = Array(modeName.lowercased())
        var i = 0
        while i + 1 < chars.count {
            if chars[i] == "c" && chars[i + 1] == "h" {
                var j = i - 1
                if j >= 0 && (chars[j] == " " || chars[j] == "-") { j -= 1 }
                var digits = ""
                while j >= 0 && chars[j] >= "0" && chars[j] <= "9" {
                    digits = String(chars[j]) + digits
                    j -= 1
                }
                if !digits.isEmpty { return Int(digits) }
            }
            i += 1
        }
        return nil
    }
}
