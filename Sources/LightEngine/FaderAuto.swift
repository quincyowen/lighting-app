import Foundation

public enum FaderAutoAction: Equatable { case none, turnOn, turnOff }

public enum FaderAuto {
    public static func action(old: Double, new: Double, isOn: Bool, autoStart: Bool, autoStop: Bool) -> FaderAutoAction {
        if autoStart && !isOn && old <= 0 && new > 0 {
            return .turnOn
        } else if autoStop && isOn && old > 0 && new <= 0 {
            return .turnOff
        } else {
            return .none
        }
    }
    
    public static func output(level: Double, isOn: Bool) -> Double {
        if !isOn {
            return 0
        } else {
            return min(1, max(0, level))
        }
    }
}