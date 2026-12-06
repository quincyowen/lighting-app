import Foundation

public enum LightkeyMovementShape {
    public static func effectKind(_ shapeName: String) -> (kind: String, exact: Bool)?
    {
        let n = shapeName.lowercased().replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "-", with: "").replacingOccurrences(of: "_", with: "").trimmingCharacters(in: .whitespaces)
        
        switch n {
        case "circle":
            return (kind: "moveCircle", exact: true)
        case "figure8", "figureeight", "eight":
            return (kind: "moveFigure8", exact: true)
        case "pan", "panline", "horizontalline":
            return (kind: "movePanSweep", exact: true)
        case "tilt", "tiltline", "verticalline":
            return (kind: "moveTiltSweep", exact: true)
        case "ballyhoo":
            return (kind: "moveBallyhoo", exact: true)
        case "ellipse", "oval", "square", "triangle", "star":
            return (kind: "moveCircle", exact: false)
        case "infinity", "lemniscate":
            return (kind: "moveFigure8", exact: false)
        case "line":
            return (kind: "movePanSweep", exact: false)
        case "random", "wander":
            return (kind: "moveBallyhoo", exact: false)
        default:
            return nil
        }
    }
}