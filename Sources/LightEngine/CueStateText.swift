import Foundation

public enum CueStateText {
    public static func text(state: String, progress: Double, wait: Double) -> String {
        switch state {
        case "running":
            let p = Int((max(0, min(1, progress)) * 100).rounded())
            return "Running \(p)%"
        case "waiting":
            let w = max(0, wait)
            return String(format: "Waiting %.1fs", w)
        case "done":
            return "Done"
        default:
            return "Idle"
        }
    }
}
