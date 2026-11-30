import Foundation

public enum LuxText {
    public static func lux(footcandles: Double) -> Double {
        return footcandles * 10.764
    }
    
    public static func text(lux: Double) -> String {
        let l = max(0, lux)
        let fc = l / 10.764
        return "\(Int(l.rounded())) lx (\(String(format: "%.1f", fc)) fc)"
    }
}
