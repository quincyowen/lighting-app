public enum PadMergeMode: Equatable { case htp, ltp }

public enum PadLayerMerge {
    public static func merge(base: [Double], pad: [Double], master: Double, mode: PadMergeMode) -> [Double] {
        let m = master.clamped(to: 0...1)
        return base.enumerated().map { i, baseValue in
            let p = (pad.count > i ? pad[i] : 0) * m
            switch mode {
            case .htp:
                return max(baseValue, p).clamped(to: 0...1)
            case .ltp:
                return (pad.count > i && pad[i] > 0) ? p.clamped(to: 0...1) : baseValue
            }
        }
    }
}

extension Double {
    fileprivate func clamped(to range: ClosedRange<Double>) -> Double {
        return max(range.lowerBound, min(range.upperBound, self))
    }
}