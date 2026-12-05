import Foundation

public enum SectionTimeline {
    /// Index of the section playing at `time` seconds: the last start that is <= time. nil before the first start or when there are no starts.
    public static func index(at time: Double, starts: [Double]) -> Int? {
        var result: Int?
        for i in starts.indices {
            if starts[i] <= time {
                result = i
            }
        }
        return result
    }
    
    /// 0...1 progress through that section. The section ends at the next start, or at `end` for the last one. nil when index(at:starts:) is nil.
    public static func progress(at time: Double, starts: [Double], end: Double) -> Double? {
        guard let i = index(at: time, starts: starts) else {
            return nil
        }
        let begin = starts[i]
        let finish = i + 1 < starts.count ? starts[i + 1] : end
        if finish <= begin {
            return 1
        } else {
            return min(max((time - begin) / (finish - begin), 0), 1)
        }
    }
}
