import Foundation

public enum MIDIClockBPM {
    public static let ticksPerBeat = 24
    
    public static func bpm(tickInterval seconds: Double) -> Double? {
        guard seconds > 0 && seconds.isFinite else {
            return nil
        }
        return 60 / (seconds * 24)
    }
    
    public static func tickInterval(bpm: Double) -> Double? {
        guard bpm > 0 && bpm.isFinite else {
            return nil
        }
        return 60 / (bpm * 24)
    }
    
    public static func bpm(tickIntervals: [Double]) -> Double? {
        let validIntervals = tickIntervals.filter { $0 > 0 && $0.isFinite }
        guard !validIntervals.isEmpty else {
            return nil
        }
        let averageInterval = validIntervals.reduce(0, +) / Double(validIntervals.count)
        return bpm(tickInterval: averageInterval)
    }
}
