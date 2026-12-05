import Foundation

public enum SetlistParser {
    /// Song titles in order, one per usable line of `text`.
    public static func titles(_ text: String) -> [String] {
        var result: [String] = []
        let lines = text.components(separatedBy: "\n")
        for raw in lines {
            var line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty || line.hasPrefix("#") || line.hasPrefix("//") || line.hasSuffix(":") { continue }
            for bullet in ["- ", "* ", "• "] {
                if line.hasPrefix(bullet) {
                    line = String(line.dropFirst(1)).trimmingCharacters(in: .whitespacesAndNewlines)
                    break
                }
            }
            let chars = Array(line)
            var digits = 0
            while digits < chars.count && chars[digits].isASCII && chars[digits].isNumber {
                digits += 1
            }
            if digits > 0 && digits < chars.count {
                let mark = chars[digits]
                if mark == "." || mark == ")" || mark == ":" {
                    line = String(chars[(digits + 1)...]).trimmingCharacters(in: .whitespacesAndNewlines)
                }
            }
            for separator in [" - ", " – "] {
                if let found = line.range(of: separator) {
                    line = String(line[line.startIndex..<found.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
                }
            }
            while line.hasSuffix(")") || line.hasSuffix("]") {
                let opener: Character = line.hasSuffix(")") ? "(" : "["
                guard let at = line.lastIndex(of: opener) else { break }
                line = String(line[line.startIndex..<at]).trimmingCharacters(in: .whitespacesAndNewlines)
            }
            if !line.isEmpty { result.append(line) }
        }
        return result
    }
}
