import Foundation

public struct WeekWindow: Equatable {
    public var startMinute: Int
    public var endMinute: Int
    public init(startMinute: Int, endMinute: Int) {
        self.startMinute = startMinute
        self.endMinute = endMinute
    }
}

public enum QuietWindow {
    public static func parse(_ text: String) -> WeekWindow? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        let components = trimmed.components(separatedBy: " ").filter { !$0.isEmpty }
        guard components.count == 2 else { return nil }
        
        let dayComponent = components[0]
        let timeComponent = components[1]
        
        // Parse day
        guard dayComponent.count >= 3 else { return nil }
        let dayAbbrev = String(dayComponent.prefix(3)).lowercased()
        let days = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"]
        guard let dayIndex = days.firstIndex(of: dayAbbrev) else { return nil }
        
        // Parse time
        let timeParts = timeComponent.split(separator: "-")
        guard timeParts.count == 2 else { return nil }
        
        let startParts = timeParts[0].split(separator: ":")
        let endParts = timeParts[1].split(separator: ":")
        guard startParts.count == 2, endParts.count == 2 else { return nil }
        
        guard let startHour = Int(startParts[0]),
              let startMinute = Int(startParts[1]),
              let endHour = Int(endParts[0]),
              let endMinute = Int(endParts[1]) else { return nil }
        
        guard startHour >= 0 && startHour <= 23,
              startMinute >= 0 && startMinute <= 59,
              endHour >= 0 && endHour <= 23,
              endMinute >= 0 && endMinute <= 59 else { return nil }
        
        let start = dayIndex * 1440 + startHour * 60 + startMinute
        var end = dayIndex * 1440 + endHour * 60 + endMinute
        
        // If window wraps past midnight
        if end <= start {
            end += 1440
        }
        
        end = end % 10080
        
        return WeekWindow(startMinute: start, endMinute: end)
    }
    
    public static func contains(_ w: WeekWindow, minute: Int) -> Bool {
        let m = (minute % 10080 + 10080) % 10080
        if w.startMinute < w.endMinute {
            return m >= w.startMinute && m < w.endMinute
        } else if w.startMinute > w.endMinute {
            return m >= w.startMinute || m < w.endMinute
        } else {
            return false
        }
    }
    
    public static func blocked(minute: Int, windows: [WeekWindow]) -> Bool {
        for window in windows {
            if contains(window, minute: minute) {
                return true
            }
        }
        return false
    }
}