import Foundation

public enum TimelineLoop {
    public static func wrap(_ time: Double, start: Double, end: Double) -> Double {
        let len = end - start
        if len <= 0 {
            return time
        }
        if time < start {
            return time
        }
        return start + (time - start).truncatingRemainder(dividingBy: len)
    }

    public static func loopsCompleted(_ time: Double, start: Double, end: Double) -> Int {
        let len = end - start
        if len <= 0 || time < start {
            return 0
        }
        return Int(((time - start) / len).rounded(.down))
    }
}
