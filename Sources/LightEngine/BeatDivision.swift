import Foundation

public enum BeatDivision {
    public static func beats(_ division: String) -> Double? {
        let trimmed = division.trimmingCharacters(in: .whitespaces)
        var isTriplet = false
        var isDotted = false
        
        if trimmed.hasSuffix("T") {
            isTriplet = true
        } else if trimmed.hasSuffix(".") {
            isDotted = true
        }
        
        let cleanedDivision = trimmed.replacingOccurrences(of: "T", with: "").replacingOccurrences(of: ".", with: "")
        
        let parts = cleanedDivision.split(separator: "/")
        
        if parts.count == 1 {
            if let n = Int(parts[0]), n > 0 {
                return Double(n * 4)
            }
        } else if parts.count == 2 {
            if let n = Int(parts[0]), let d = Int(parts[1]), d > 0 {
                let beats = Double(n * 4) / Double(d)
                if isTriplet {
                    return beats * 2.0 / 3.0
                } else if isDotted {
                    return beats * 1.5
                }
                return beats
            }
        }
        
        return nil
    }
    
    public static func seconds(_ division: String, bpm: Double) -> Double? {
        guard bpm > 0, let beats = BeatDivision.beats(division) else {
            return nil
        }
        return beats * 60 / bpm
    }
}
