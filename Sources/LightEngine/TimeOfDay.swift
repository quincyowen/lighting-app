import Foundation

public enum TimeOfDay {
    /// Minutes since midnight, or nil.
    public static func parse(_ text: String) -> Int? {
        let trimmedText = text.trimmingCharacters(in: .whitespaces).lowercased()
        
        if trimmedText == "noon" {
            return 720
        } else if trimmedText == "midnight" {
            return 0
        }
        
        var timeText = trimmedText
        var isPM = false
        
        if timeText.hasSuffix("am") || timeText.hasSuffix("pm") {
            isPM = timeText.hasSuffix("pm")
            timeText = timeText.dropLast(2).trimmingCharacters(in: .whitespaces)
        }
        
        let components = timeText.split(separator: ":")
        
        guard let hourString = components.first, let minuteString = components.last else {
            return nil
        }
        
        guard let hour = Int(hourString), let minute = Int(minuteString) else {
            return nil
        }
        
        guard minute >= 0 && minute <= 59 else {
            return nil
        }
        
        if isPM && hour != 12 {
            return (hour + 12) * 60 + minute
        } else if !isPM && hour == 12 {
            return minute
        } else {
            return hour * 60 + minute
        }
    }
    
    public static func format(_ minutes: Int, twelveHour: Bool) -> String {
        let normalizedMinutes = ((minutes % 1440) + 1440) % 1440
        let hour = normalizedMinutes / 60
        let minute = normalizedMinutes % 60
        
        if twelveHour {
            let hour12 = hour % 12 == 0 ? 12 : hour % 12
            return "\(hour12):" + String(format: "%02d", minute) + (hour < 12 ? " AM" : " PM")
        } else {
            return String(format: "%02d:%02d", hour, minute)
        }
    }
}
