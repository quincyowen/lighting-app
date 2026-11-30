import Foundation

public enum ModeLabel {
    public static func label(mode: String, channels: Int) -> String {
        let trimmedMode = mode.trimmingCharacters(in: .whitespaces)
        
        if trimmedMode.isEmpty && channels <= 0 {
            return "?"
        } else if trimmedMode.isEmpty {
            return "\(channels)ch"
        } else if channels <= 0 {
            return trimmedMode
        } else {
            return "\(trimmedMode) (\(channels)ch)"
        }
    }
}
