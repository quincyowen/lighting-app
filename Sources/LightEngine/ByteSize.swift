import Foundation

public enum ByteSize {
    public static func format(_ bytes: Int) -> String {
        let bytes = max(bytes, 0)
        let units = ["B", "KB", "MB", "GB", "TB"]
        if bytes < 1000 { return "\(bytes) B" }
        var value = Double(bytes)
        var unitIndex = 0
        
        while value >= 1000 && unitIndex < units.count - 1 {
            value /= 1000
            unitIndex += 1
        }
        
        if value < 10 {
            return String(format: "%.1f", value) + " " + units[unitIndex]
        } else {
            return "\(Int(value.rounded())) " + units[unitIndex]
        }
    }
}
