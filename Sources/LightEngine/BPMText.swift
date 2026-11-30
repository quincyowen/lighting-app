import Foundation

public enum BPMText {
    public static func text(_ bpm: Double?) -> String {
        guard let bpm = bpm, bpm.isFinite, bpm > 0 else {
            return "-- BPM"
        }
        return String(format: "%.1f BPM", bpm)
    }
}
