import Foundation

public enum RefreshText {
    public static func text(hz: Double) -> String {
        if hz <= 0 || !hz.isFinite {
            return "--"
        } else {
            let frameTime = 1000 / hz
            return String(format: "%.0f Hz (%.1f ms)", hz, frameTime)
        }
    }
}
