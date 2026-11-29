import Foundation

public enum AutosaveTimer {
    public static func due(lastSave: Double, lastEdit: Double?, now: Double, interval: Double) -> Bool {
        guard let lastEdit = lastEdit else {
            return false
        }
        
        guard lastEdit > lastSave else {
            return false
        }
        
        return now - lastSave >= interval
    }
    
    public static func settled(lastSave: Double, lastEdit: Double?, now: Double, quiet: Double) -> Bool {
        guard let lastEdit = lastEdit else {
            return false
        }
        
        guard lastEdit > lastSave else {
            return false
        }
        
        return now - lastEdit >= quiet
    }
}