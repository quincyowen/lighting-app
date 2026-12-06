import Foundation

public enum ShowFileStatus: Equatable {
    case ok
    case needsUpgrade(from: Int)
    case tooNew(version: Int)
    case notAShow
}

public enum ShowFileVersionCheck {
    public static let format: String = "lighting-show"
    public static func check(format: String?, version: Int?, current: Int) -> ShowFileStatus {
        guard let format = format, format == "lighting-show" else {
            return .notAShow
        }
        
        guard let version = version else {
            return .needsUpgrade(from: 0)
        }
        
        if version < 1 {
            return .notAShow
        }
        
        if version == current {
            return .ok
        } else if version < current {
            return .needsUpgrade(from: version)
        } else {
            return .tooNew(version: version)
        }
    }
}