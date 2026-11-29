import Foundation

public enum BackupName {
    public static func name(base: String, date: String, existing: [String], ext: String) -> String {
        var candidate = "\(base) \(date).\(ext)"
        
        if !existing.contains(candidate) {
            return candidate
        }
        
        var n = 2
        while true {
            candidate = "\(base) \(date) (\(n)).\(ext)"
            if !existing.contains(candidate) {
                return candidate
            }
            n += 1
        }
    }
}