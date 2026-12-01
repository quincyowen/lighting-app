import Foundation

public enum NthWeekday {
    /// 1 = Sunday ... 7 = Saturday.
    public static func weekday(year: Int, month: Int, day: Int) -> Int {
        let t = [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4]
        let y = month < 3 ? year - 1 : year
        let w = (y + y/4 - y/100 + y/400 + t[month - 1] + day) % 7
        return w + 1
    }
    
    public static func daysInMonth(year: Int, month: Int) -> Int {
        switch month {
        case 1, 3, 5, 7, 8, 10, 12:
            return 31
        case 4, 6, 9, 11:
            return 30
        case 2:
            if (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 {
                return 29
            } else {
                return 28
            }
        default:
            return 0
        }
    }
    
    /// Day of month of the nth `weekday` (n = 1...5, or -1 for the last one). nil if it doesn't exist or inputs are invalid.
    public static func day(n: Int, weekday: Int, year: Int, month: Int) -> Int? {
        // Validate inputs
        guard month >= 1 && month <= 12 else { return nil }
        guard weekday >= 1 && weekday <= 7 else { return nil }
        guard n == -1 || (n >= 1 && n <= 5) else { return nil }
        
        let daysInMonth = NthWeekday.daysInMonth(year: year, month: month)
        
        if n >= 1 {
            // Find the first occurrence of the weekday in the month
            let first = 1 + (weekday - NthWeekday.weekday(year: year, month: month, day: 1) + 7) % 7
            let d = first + 7 * (n - 1)
            return d <= daysInMonth ? d : nil
        } else {
            // Find the last occurrence of the weekday in the month
            let last = daysInMonth
            return last - (NthWeekday.weekday(year: year, month: month, day: last) - weekday + 7) % 7
        }
    }
}