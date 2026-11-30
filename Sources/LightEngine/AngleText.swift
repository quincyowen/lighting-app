import Foundation

public enum AngleText {
    public static func text(_ degrees: Double) -> String {
        let normalizedDegrees = degrees - 360 * floor((degrees + 180) / 360)
        let formattedString = String(format: "%+.1f°", normalizedDegrees)
        return formattedString == "+0.0°" || formattedString == "-0.0°" ? "0.0°" : formattedString
    }
}
