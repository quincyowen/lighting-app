import Foundation

public enum TempoNudge {
    public static let range: ClosedRange<Double> = 20...300
    
    public static func nudged(_ bpm: Double, percent: Double) -> Double {
        let result = bpm * (1 + percent / 100)
        return min(max(result, range.lowerBound), range.upperBound)
    }
    
    public static func halved(_ bpm: Double) -> Double {
        let result = bpm / 2
        return result >= range.lowerBound ? result : bpm
    }
    
    public static func doubled(_ bpm: Double) -> Double {
        let result = bpm * 2
        return result <= range.upperBound ? result : bpm
    }
}
