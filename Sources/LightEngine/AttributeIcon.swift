import Foundation

public enum AttributeIcon {
    public static func symbol(_ attribute: String) -> String {
        let a = attribute.lowercased()
        
        if a.contains("dim") || a.contains("intens") {
            return "sun.max"
        } else if a.contains("pan") || a.contains("tilt") || a.contains("position") {
            return "move.3d"
        } else if a.contains("red") || a.contains("green") || a.contains("blue") || a.contains("white") || a.contains("amber") || a.contains("color") || a.contains("colour") || a.contains("hue") || a.contains("cyan") || a.contains("magenta") || a.contains("yellow") {
            return "paintpalette"
        } else if a.contains("gobo") {
            return "circle.grid.cross"
        } else if a.contains("zoom") || a.contains("focus") || a.contains("iris") {
            return "scope"
        } else if a.contains("strobe") || a.contains("shutter") {
            return "bolt"
        } else {
            return "slider.horizontal.3"
        }
    }
}
