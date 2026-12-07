import Foundation

public enum MIDISPPBeats {
    public static func beats(_ position: Int) -> Double? {
        guard position >= 0 && position <= 16383 else {
            return nil
        }
        return Double(position) / 4
    }
}
