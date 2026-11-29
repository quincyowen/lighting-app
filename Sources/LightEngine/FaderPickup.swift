import Foundation

public enum FaderPickup {
    public static func crossed(previous: Double, current: Double, target: Double) -> Bool {
        (previous - target) * (current - target) <= 0
    }
    
    public static func accept(picked: Bool, previous: Double, current: Double, target: Double, threshold: Double) -> Bool {
        picked || abs(current - target) <= threshold || crossed(previous: previous, current: current, target: target)
    }
}