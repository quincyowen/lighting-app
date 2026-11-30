import Foundation

public enum BackupPrune {
    /// backups: file name → modification time in seconds. Returns names to delete, sorted ascending.
    public static func toDelete(_ backups: [String: Double], keepNewest: Int, keepDays: Int, now: Double) -> [String] {
        // Order backups by time descending, ties by name ascending
        let sortedBackups = backups.sorted { backup1, backup2 in
            if backup1.value != backup2.value {
                return backup1.value > backup2.value // Time descending
            }
            return backup1.key < backup2.key // Name ascending for ties
        }
        
        var keepSet = Set<String>()
        
        // Keep the first max(0, keepNewest) backups
        let keepCount = max(0, keepNewest)
        for i in 0..<min(keepCount, sortedBackups.count) {
            keepSet.insert(sortedBackups[i].key)
        }
        
        // For each day with 0 <= d < keepDays, also keep the first backup from that day
        var daysSeen = Set<Int>()
        for (name, time) in sortedBackups {
            if daysSeen.count >= keepDays {
                break
            }
            
            let day = Int(floor((now - time) / 86400))
            if day >= 0 && day < keepDays && !daysSeen.contains(day) {
                keepSet.insert(name)
                daysSeen.insert(day)
            }
        }
        
        // Return backups not kept, sorted by name ascending
        let toDelete = backups.keys.filter { !keepSet.contains($0) }.sorted()
        return toDelete
    }
}