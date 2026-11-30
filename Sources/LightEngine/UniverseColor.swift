import Foundation

public enum UniverseColor {
    public static let palette: [String] = ["#E53935", "#FB8C00", "#FDD835", "#43A047", "#00ACC1", "#1E88E5", "#8E24AA", "#D81B60"]
    
    public static func hex(universe: Int) -> String {
        if universe < 1 {
            return "#9E9E9E"
        } else {
            let index = (universe - 1) % 8
            return palette[index]
        }
    }
}
