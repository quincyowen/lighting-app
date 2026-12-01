import Foundation

public enum SunTimes {
    public static func dayOfYear(year: Int, month: Int, day: Int) -> Int {
        let daysInMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
        let isLeapYear = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
        var dayOfYear = 0
        for i in 0..<month-1 {
            dayOfYear += daysInMonth[i]
        }
        dayOfYear += day
        if month > 2 && isLeapYear {
            dayOfYear += 1
        }
        return dayOfYear
    }
    
    /// Minutes after 00:00 UTC of that date (may be above 1440 or below 0). nil when the sun doesn't rise/set that day.
    public static func sunriseUTC(year: Int, month: Int, day: Int, latitude: Double, longitude: Double) -> Double? {
        let dayOfYear = dayOfYear(year: year, month: month, day: day)
        let g = 2 * .pi / 365 * Double(dayOfYear - 1)
        
        let eqtime = 229.18 * (0.000075 + 0.001868 * cos(g) - 0.032077 * sin(g) - 0.014615 * cos(2 * g) - 0.040849 * sin(2 * g))
        
        let decl = 0.006918 - 0.399912 * cos(g) + 0.070257 * sin(g) - 0.006758 * cos(2 * g) + 0.000907 * sin(2 * g) - 0.002697 * cos(3 * g) + 0.00148 * sin(3 * g)
        
        let lat = latitude * .pi / 180
        let c = (cos(90.833 * .pi / 180) / (cos(lat) * cos(decl))) - tan(lat) * tan(decl)
        
        guard c >= -1 && c <= 1 else {
            return nil
        }
        
        let ha = acos(c) * 180 / .pi
        
        let sunrise = 720 - 4 * (longitude + ha) - eqtime
        
        return sunrise
    }
    
    public static func sunsetUTC(year: Int, month: Int, day: Int, latitude: Double, longitude: Double) -> Double? {
        let dayOfYear = dayOfYear(year: year, month: month, day: day)
        let g = 2 * .pi / 365 * Double(dayOfYear - 1)
        
        let eqtime = 229.18 * (0.000075 + 0.001868 * cos(g) - 0.032077 * sin(g) - 0.014615 * cos(2 * g) - 0.040849 * sin(2 * g))
        
        let decl = 0.006918 - 0.399912 * cos(g) + 0.070257 * sin(g) - 0.006758 * cos(2 * g) + 0.000907 * sin(2 * g) - 0.002697 * cos(3 * g) + 0.00148 * sin(3 * g)
        
        let lat = latitude * .pi / 180
        let c = (cos(90.833 * .pi / 180) / (cos(lat) * cos(decl))) - tan(lat) * tan(decl)
        
        guard c >= -1 && c <= 1 else {
            return nil
        }
        
        let ha = acos(c) * 180 / .pi
        
        let sunset = 720 - 4 * (longitude - ha) - eqtime
        
        return sunset
    }
}