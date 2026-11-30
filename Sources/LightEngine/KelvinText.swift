import Foundation

public enum KelvinText {
    public static func text(_ kelvin: Double) -> String {
        if kelvin <= 0 {
            return "-- K"
        } else {
            return "\(Int(kelvin.rounded())) K"
        }
    }
    
    public static func warmth(_ kelvin: Double) -> String {
        if kelvin <= 0 {
            return "unknown"
        } else if kelvin < 3500 {
            return "warm"
        } else if kelvin < 5000 {
            return "neutral"
        } else {
            return "cool"
        }
    }
}
