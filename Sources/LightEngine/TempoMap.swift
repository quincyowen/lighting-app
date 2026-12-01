import Foundation

public struct TempoMap {
    private let ppq: Double
    private let map: [(Int, Int)]
    public init(ppq: Int, tempos: [[Int]]) {
        self.ppq = Double(ppq <= 0 ? 480 : ppq)
        var byTick: [Int: Int] = [:]
        for e in tempos where e.count >= 2 && e[0] >= 0 && e[1] > 0 { byTick[e[0]] = e[1] }
        if byTick[0] == nil { byTick[0] = 500000 }
        map = byTick.keys.sorted().map { ($0, byTick[$0]!) }
    }
    public func seconds(atTick tick: Int) -> Double {
        if tick <= 0 { return 0 }
        var total = 0.0
        for (i, e) in map.enumerated() {
            let end = i + 1 < map.count ? min(map[i + 1].0, tick) : tick
            if end <= e.0 { break }
            total += Double(end - e.0) * Double(e.1) / ppq / 1_000_000
        }
        return total
    }
    public func tick(atSeconds seconds: Double) -> Int {
        if seconds <= 0 { return 0 }
        var t = 0.0
        for (i, e) in map.enumerated() {
            let secPerTick = Double(e.1) / ppq / 1_000_000
            if i + 1 < map.count {
                let segTime = Double(map[i + 1].0 - e.0) * secPerTick
                if t + segTime >= seconds { return Int((Double(e.0) + (seconds - t) / secPerTick).rounded()) }
                t += segTime
            } else {
                return Int((Double(e.0) + (seconds - t) / secPerTick).rounded())
            }
        }
        return 0
    }
    public func bpm(atTick tick: Int) -> Double {
        let t = max(0, tick)
        var tempo = map[0].1
        for e in map where e.0 <= t { tempo = e.1 }
        return 60_000_000 / Double(tempo)
    }
}
