import Foundation

public enum TempoFold {
    /// Double or halve bpm until it lies in low..<high. nil when bpm <= 0, low <= 0 or high < 2 * low.
    public static func folded(_ bpm: Double, low: Double = 80, high: Double = 160) -> Double?
    {
        guard bpm > 0, low > 0, high >= 2 * low else { return nil }
        
        var b = bpm
        while b < low {
            b *= 2
        }
        while b >= high {
            b /= 2
        }
        return b
    }
    
    /// Of bpm * 0.5, bpm and bpm * 2, the one closest to reference (ties → the earlier in that list). bpm <= 0 → nil.
    public static func nearest(_ bpm: Double, to reference: Double) -> Double?
    {
        guard bpm > 0 else { return nil }
        
        let candidates = [bpm * 0.5, bpm, bpm * 2]
        var bestCandidate = candidates[0]
        var bestDistance = abs(candidates[0] - reference)
        
        for candidate in candidates.dropFirst() {
            let distance = abs(candidate - reference)
            if distance < bestDistance {
                bestDistance = distance
                bestCandidate = candidate
            }
        }
        
        return bestCandidate
    }
}