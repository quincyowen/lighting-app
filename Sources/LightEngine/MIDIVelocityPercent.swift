import Foundation

public enum MIDIVelocityPercent {
    public static func percent(_ velocity: Int) -> Int {
        let v = min(max(velocity, 0), 127)
        return Int((Double(v) * 100 / 127).rounded())
    }
}
