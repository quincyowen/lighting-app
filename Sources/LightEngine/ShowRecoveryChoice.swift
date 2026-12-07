import Foundation

public enum RecoveryChoice: Equatable {
    case openSaved
    case offerAutosave
    case openAutosave
    case nothing
}

public enum ShowRecoveryChoice {
    public static func choose(savedAt: Double?, autosaveAt: Double?, autosaveBytes: Int) -> RecoveryChoice {
        let usable = autosaveAt != nil && autosaveBytes > 0
        
        if savedAt == nil {
            if usable {
                return .openAutosave
            } else {
                return .nothing
            }
        } else {
            if usable && autosaveAt! > savedAt! + 1 {
                return .offerAutosave
            } else {
                return .openSaved
            }
        }
    }
}