import Foundation

public enum RangeCoverage {
    public static func gaps(_ ranges: [CapabilityRange]) -> [[Int]] {
        var covered = [Bool](repeating: false, count: 256)
        for r in ranges where r.dmxFrom <= r.dmxTo {
            let lo = max(0, r.dmxFrom), hi = min(255, r.dmxTo)
            if lo <= hi { for v in lo...hi { covered[v] = true } }
        }
        var out: [[Int]] = []
        var start: Int? = nil
        for v in 0...256 {
            let free = v < 256 && !covered[v]
            if free, start == nil { start = v }
            if !free, let s = start { out.append([s, v - 1]); start = nil }
        }
        return out
    }
    public static func overlaps(_ ranges: [CapabilityRange]) -> [String] {
        var out: [String] = []
        for i in ranges.indices where ranges[i].dmxFrom <= ranges[i].dmxTo {
            for j in ranges.indices where j > i && ranges[j].dmxFrom <= ranges[j].dmxTo {
                if max(ranges[i].dmxFrom, ranges[j].dmxFrom) <= min(ranges[i].dmxTo, ranges[j].dmxTo) {
                    out.append("\(ranges[i].name)/\(ranges[j].name)")
                }
            }
        }
        return out
    }
}

