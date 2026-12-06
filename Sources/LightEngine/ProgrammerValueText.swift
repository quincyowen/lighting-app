import Foundation

public enum ProgrammerValueText {
    public enum Mode { case percent, dmx, hex }
    public static func text(_ value: Double, mode: Mode) -> String {
        let clamped = min(max(value, 0), 1)
        switch mode {
        case .percent:
            return "\(Int((clamped * 100).rounded()))%"
        case .dmx:
            return "\(Int((clamped * 255).rounded()))"
        case .hex:
            return String(format: "%02X", Int((clamped * 255).rounded()))
        }
    }
}