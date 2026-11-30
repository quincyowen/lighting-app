import Foundation

public enum CueLoop {
    public static func sequence(count: Int, loops: [Int: [Int]], limit: Int) -> [Int] {
        guard limit > 0 else { return [] }
        var counter: [Int: Int] = [:]
        var out: [Int] = []
        var i = 0
        while i < count && out.count < limit {
            out.append(i)
            if let l = loops[i], l.count >= 2, l[0] >= 0, l[0] <= i, l[1] >= 1, counter[i, default: 0] < l[1] {
                counter[i, default: 0] += 1
                for k in counter.keys where k >= l[0] && k < i { counter[k] = 0 }
                i = l[0]
            } else {
                i += 1
            }
        }
        return out
    }
}
