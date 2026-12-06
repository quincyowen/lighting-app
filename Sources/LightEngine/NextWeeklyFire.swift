import Foundation

public enum NextWeeklyFire {
    public static let minutesPerWeek = 10080
    
    public static func minuteOfWeek(weekday: Int, hour: Int, minute: Int) -> Int? {
        guard weekday >= 0 && weekday <= 6,
              hour >= 0 && hour <= 23,
              minute >= 0 && minute <= 59 else {
            return nil
        }
        
        return weekday * 1440 + hour * 60 + minute
    }
    
    public static func minutesUntilNext(now: Int, weekdays: [Int], hour: Int, minute: Int, includeNow: Bool) -> Int? {
        guard now >= 0 && now < minutesPerWeek,
              hour >= 0 && hour <= 23,
              minute >= 0 && minute <= 59 else {
            return nil
        }
        
        var minDistance = Int.max
        
        for weekday in weekdays {
            guard weekday >= 0 && weekday <= 6 else {
                continue
            }
            
            guard let fireMinute = minuteOfWeek(weekday: weekday, hour: hour, minute: minute) else {
                continue
            }
            
            let distance = (fireMinute - now) % minutesPerWeek
            let nonNegativeDistance = ((distance % minutesPerWeek) + minutesPerWeek) % minutesPerWeek
            
            if nonNegativeDistance < minDistance {
                minDistance = nonNegativeDistance
            }
        }
        
        // If we found no valid weekdays, return nil
        guard minDistance != Int.max else {
            return nil
        }
        
        // If distance is 0 and includeNow is false, return 10080 (next week)
        if minDistance == 0 && !includeNow {
            return minutesPerWeek
        }
        
        return minDistance
    }
    
    public static func text(minutes: Int) -> String {
        if minutes <= 0 {
            return "now"
        } else if minutes < 60 {
            return "in \(minutes)m"
        } else if minutes < 1440 {
            let hours = minutes / 60
            let remainingMinutes = minutes % 60
            return "in \(hours)h \(remainingMinutes)m"
        } else {
            let days = minutes / 1440
            let remainingHours = (minutes % 1440) / 60
            return "in \(days)d \(remainingHours)h"
        }
    }
}