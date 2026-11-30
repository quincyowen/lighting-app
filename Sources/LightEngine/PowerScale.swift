import Foundation

public enum PowerScale {
    public static func draw(watts: [String: Double], levels: [String: Double]) -> Double {
        levels.reduce(0) { $0 + (watts[$1.key] ?? 0) * min(1, max(0, $1.value)) }
    }
    public static func factor(watts: [String: Double], levels: [String: Double], budget: Double) -> Double {
        if budget <= 0 { return 0 }
        let d = draw(watts: watts, levels: levels)
        return d <= budget ? 1 : budget / d
    }
    public static func scaled(watts: [String: Double], levels: [String: Double], budget: Double) -> [String: Double] {
        let f = factor(watts: watts, levels: levels, budget: budget)
        return levels.mapValues { min(1, max(0, $0)) * f }
    }
}
