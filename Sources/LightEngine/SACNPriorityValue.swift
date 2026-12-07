import Foundation

public enum SACNPriorityValue {
    public static func value(_ setting: Int?) -> Int {
        if let setting = setting {
            return min(max(setting, 0), 200)
        } else {
            return 100
        }
    }
}
