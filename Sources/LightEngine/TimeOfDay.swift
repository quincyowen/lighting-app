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
        var suffix: String? = nil
        if timeText.hasSuffix("am") || timeText.hasSuffix("pm") {
            suffix = String(timeText.suffix(2))
            timeText = timeText.dropLast(2).trimmingCharacters(in: .whitespaces)
        }
        let parts = timeText.split(separator: ":", omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 1 || parts.count == 2 else { return nil }
        let hourText = parts[0]
        guard (1...2).contains(hourText.count), hourText.allSatisfy({ $0.isASCII && $0.isNumber }), let hour = Int(hourText) else { return nil }
        var minute = 0
        if parts.count == 2 {
            let mm = parts[1]
            guard mm.count == 2, mm.allSatisfy({ $0.isASCII && $0.isNumber }), let m = Int(mm), m <= 59 else { return nil }
            minute = m
        }
        if let suffix = suffix {
            guard (1...12).contains(hour) else { return nil }
            let h24 = suffix == "am" ? (hour == 12 ? 0 : hour) : (hour == 12 ? 12 : hour + 12)
            return h24 * 60 + minute
        }
        guard parts.count == 2, (0...23).contains(hour) else { return nil }
        return hour * 60 + minute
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
