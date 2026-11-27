import Foundation

public enum TimeEntry {
    public static func parse(_ text: String) -> Double?
    {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if t.isEmpty {
            return nil
        }
        
        var trimmedText = t
        if t.hasSuffix("s") {
            trimmedText = String(t.dropLast())
        }
        
        let pieces = trimmedText.split(separator: ":", omittingEmptySubsequences: false)
        
        if pieces.count > 3 {
            return nil
        }
        
        var total = 0.0
        
        for piece in pieces {
            guard let value = Double(String(piece)), value >= 0 else {
                return nil
            }
            
            total = total * 60 + value
        }
        
        return total
    }
    
    public static func format(_ seconds: Double) -> String
    {
        if seconds < 60 {
            if seconds == seconds.rounded() {
                return "\(Int(seconds))s"
            } else {
                return String(format: "%.1fs", seconds)
            }
        } else {
            let total = Int(seconds)
            return "\(total / 60):" + String(format: "%02d", total % 60)
        }
    }
}