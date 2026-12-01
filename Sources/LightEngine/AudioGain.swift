import Foundation

public enum AudioGain {
    /// 20 * log10(linear); nil when linear <= 0.
    public static func decibels(_ linear: Double) -> Double? {
        guard linear > 0 else { return nil }
        return 20 * log10(linear)
    }
    
    public static func linear(_ decibels: Double) -> Double {
        return pow(10, decibels / 20)
    }
    
    /// "-6.0 dB", "+3.5 dB", "0.0 dB", "-inf dB".
    public static func text(linear: Double) -> String {
        guard let db = decibels(linear) else { return "-inf dB" }
        let r = (db * 10).rounded() / 10
        if r > 0 {
            return "+" + String(format: "%.1f", r) + " dB"
        } else if r == 0 {
            return "0.0 dB"
        } else {
            return String(format: "%.1f", r) + " dB"
        }
    }
}
