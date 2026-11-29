import Foundation

public enum ClockText {
    public static func format(seconds: Int) -> String {
        let seconds = max(seconds, 0)
        if seconds < 3600 {
            let minutes = seconds / 60
            let remainingSeconds = seconds % 60
            return "\(minutes):\(String(format: "%02d", remainingSeconds))"
        } else {
            let hours = seconds / 3600
            let remainingMinutes = (seconds % 3600) / 60
            let remainingSeconds = (seconds % 3600) % 60
            return "\(hours):\(String(format: "%02d", remainingMinutes)):\(String(format: "%02d", remainingSeconds))"
        }
    }
}
