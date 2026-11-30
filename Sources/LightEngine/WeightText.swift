import Foundation

public enum WeightText {
    public static func text(kg: Double, imperial: Bool) -> String {
        let k = max(0, kg)
        if imperial {
            let lb = k * 2.20462
            return String(format: "%.1f lb", lb)
        } else {
            return String(format: "%.1f kg", k)
        }
    }
    
    public static func total(_ kgs: [Double]) -> Double {
        return kgs.filter { $0 > 0 }.reduce(0, +)
    }
}
