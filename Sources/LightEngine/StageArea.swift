import Foundation

public enum StageArea {
    /// x: 0...1 left to right as seen from the audience. y: 0 downstage ... 1 upstage.
    public static func name(x: Double, y: Double) -> String {
        let clampedX = max(0, min(1, x))
        let clampedY = max(0, min(1, y))
        
        let column: String
        if clampedX < 1/3 {
            column = "R"
        } else if clampedX < 2/3 {
            column = "C"
        } else {
            column = "L"
        }
        
        let row: String
        if clampedY < 1/3 {
            row = "D"
        } else if clampedY < 2/3 {
            row = ""
        } else {
            row = "U"
        }
        
        if row.isEmpty {
            switch column {
            case "R":
                return "SR"
            case "C":
                return "C"
            case "L":
                return "SL"
            default:
                fatalError("Unexpected column value")
            }
        } else {
            return row + "S" + column
        }
    }
}
