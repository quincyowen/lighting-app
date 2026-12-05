import Foundation

public enum CueNameSuggest {
    /// "Cue N", N = 1 + the largest whole number in an existing name of the form "Cue <integer>"; "Cue 1" when none.
    public static func next(existing: [String]) -> String {
        var top = 0
        for name in existing {
            let t = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard t.hasPrefix("cue "), let rest = Int(t.dropFirst(4).trimmingCharacters(in: .whitespaces)) else { continue }
            if rest > top {
                top = rest
            }
        }
        return "Cue \(top + 1)"
    }
    
    /// `base` (trimmed) if no existing name equals it, else "base 2", "base 3", ... the first unused.
    public static func unique(_ base: String, existing: [String]) -> String {
        let taken = Set(existing.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() })
        let b = base.trimmingCharacters(in: .whitespacesAndNewlines)
        if !taken.contains(b.lowercased()) {
            return b
        } else {
            var n = 2
            while taken.contains("\(b) \(n)".lowercased()) {
                n += 1
            }
            return "\(b) \(n)"
        }
    }
}
