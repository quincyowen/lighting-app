import Foundation

public enum WordWrap {
    public static func wrap(_ text: String, width: Int) -> [String] {
        let w = max(1, width)
        let words = text.split(separator: .whitespacesAndNewlines).compactMap { String($0) }
        
        guard !words.isEmpty else {
            return []
        }
        
        var lines: [[String]] = []
        var currentLine: [String] = []
        
        for word in words {
            if let lastWord = currentLine.last, lastWord.count + 1 + word.count <= w {
                currentLine.append(word)
            } else {
                lines.append(currentLine)
                currentLine = [word]
            }
        }
        
        if !currentLine.isEmpty {
            lines.append(currentLine)
        }
        
        return lines.map { $0.joined(separator: " ") }
    }
}
