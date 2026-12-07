import Foundation

public enum CameraViewPreset {
    public static let names: [String] = ["front", "back", "left", "right", "top", "iso"]
    
    public static func angles(_ name: String) -> (azimuth: Double, elevation: Double)? {
        let key = name.trimmingCharacters(in: .whitespaces).lowercased()
        switch key {
        case "front":
            return (0, 15)
        case "back":
            return (180, 15)
        case "left":
            return (270, 15)
        case "right":
            return (90, 15)
        case "top":
            return (0, 89)
        case "iso":
            return (45, 35)
        default:
            return nil
        }
    }
}