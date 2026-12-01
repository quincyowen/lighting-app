import Foundation

public enum WeekdayMaskText {
    /// days: 7 flags, Sunday first (index 0 = Sun ... 6 = Sat).
    public static func text(_ days: [Bool]) -> String {
        guard days.count == 7 else {
            return ""
        }
        
        let names = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        var on: [Int] = []
        
        for (index, day) in days.enumerated() {
            if day {
                on.append(index)
            }
        }
        
        switch on.count {
        case 0:
            return "Never"
        case 7:
            return "Every day"
        case 5 where on == [1, 2, 3, 4, 5]:
            return "Weekdays"
        case 2 where on == [0, 6]:
            return "Weekends"
        default:
            return on.map { names[$0] }.joined(separator: ", ")
        }
    }
}
