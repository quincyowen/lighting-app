import Foundation

public struct AgendaRule: Equatable {
    public var weekday: Int   // 1 = Sunday ... 7 = Saturday
    public var hour: Int
    public var minute: Int
    public var cueID: String
    public init(weekday: Int, hour: Int, minute: Int, cueID: String) { self.weekday = weekday; self.hour = hour; self.minute = minute; self.cueID = cueID }
}

public enum Agenda {
    public static let minutesPerWeek = 10080
    public static func minuteOfWeek(weekday: Int, hour: Int, minute: Int) -> Int {
        return (weekday - 1) * 1440 + hour * 60 + minute
    }
    
    public static func wrap(_ v: Int) -> Int {
        return ((v % minutesPerWeek) + minutesPerWeek) % minutesPerWeek
    }
    
    public static func minutesUntil(_ rule: AgendaRule, now: Int) -> Int {
        let m = minuteOfWeek(weekday: rule.weekday, hour: rule.hour, minute: rule.minute)
        return wrap(m - now)
    }
    
    public static func due(_ rules: [AgendaRule], previous: Int, now: Int) -> [String] {
        if previous == now {
            return []
        }
        
        let span = wrap(now - previous)
        
        return rules.compactMap { rule in
            let m = minuteOfWeek(weekday: rule.weekday, hour: rule.hour, minute: rule.minute)
            let diff = wrap(m - previous)
            
            if (1 <= diff) && (diff <= span) {
                return rule.cueID
            }
            return nil
        }
    }
}