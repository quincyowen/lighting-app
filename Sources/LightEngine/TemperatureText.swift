import Foundation

public enum TemperatureText {
    public static func text(celsius: Double?) -> String {
        guard let celsius = celsius else {
            return "--"
        }
        let c = Int(celsius.rounded())
        let f = Int((celsius * 9 / 5 + 32).rounded())
        return "\(c) °C (\(f) °F)"
    }
    
    public static func status(celsius: Double?, limit: Double) -> String {
        guard let celsius = celsius else {
            return "unknown"
        }
        return celsius >= limit ? "hot" : "ok"
    }
}
