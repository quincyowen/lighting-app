import Foundation

public enum WordWrap {
    public static func wrap(_ text: String, width: Int) -> [String] {
        let w = max(1, width)
        var words: [String] = []
        for piece in text.split(whereSeparator: { $0 == " " || $0 == "\n" }) {
            var rest = Substring(piece)
            while rest.count > w {
                words.append(String(rest.prefix(w)))
                rest = rest.dropFirst(w)
            }
            if !rest.isEmpty { words.append(String(rest)) }
        }
        guard let first = words.first else { return [] }
        var lines: [String] = []
        var current = first
        for word in words.dropFirst() {
            if current.count + 1 + word.count <= w {
                current += " " + word
            } else {
                lines.append(current)
                current = word
            }
        }
        lines.append(current)
        return lines
    }
}
