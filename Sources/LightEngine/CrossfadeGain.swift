import Foundation

public enum CrossfadeGain {
    public enum Curve: String, CaseIterable { case linear, equalPower }
    public static func gains(_ t: Double, curve: Curve) -> (outgoing: Double, incoming: Double) {
        let clampedT = max(0, min(1, t))
        switch curve {
        case .linear:
            return (1 - clampedT, clampedT)
        case .equalPower:
            return (cos(clampedT * Double.pi / 2), sin(clampedT * Double.pi / 2))
        }
    }
}
