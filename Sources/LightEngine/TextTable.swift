import Foundation

public enum TextTable {
    public static func render(header: [String], rows: [[String]], maxWidth: Int) -> String {
        let cols = header.count
        let limit = max(maxWidth, 2)
        func cut(_ s: String) -> String { s.count > limit ? String(s.prefix(limit - 1)) + "\u{2026}" : s }
        let head = header.map(cut)
        let body: [[String]] = rows.map { r in
            (0..<cols).map { i in cut(i < r.count ? r[i] : "") }
        }
        var widths: [Int] = []
        var numeric: [Bool] = []
        for c in 0..<cols {
            var w = head[c].count
            var any = false
            var allNum = true
            for r in body {
                w = max(w, r[c].count)
                if !r[c].isEmpty {
                    any = true
                    if Double(r[c]) == nil { allNum = false }
                }
            }
            widths.append(w)
            numeric.append(any && allNum)
        }
        func line(_ cells: [String]) -> String {
            var parts: [String] = []
            for c in 0..<cols {
                let pad = String(repeating: " ", count: widths[c] - cells[c].count)
                parts.append(numeric[c] ? pad + cells[c] : cells[c] + pad)
            }
            var s = parts.joined(separator: "  ")
            while s.hasSuffix(" ") { s.removeLast() }
            return s
        }
        var lines = [line(head)]
        lines.append(widths.map { String(repeating: "-", count: $0) }.joined(separator: "  "))
        for r in body { lines.append(line(r)) }
        return lines.joined(separator: "\n")
    }
}
