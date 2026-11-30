import Foundation

public enum BatteryText {
    public static func text(percent: Int?, charging: Bool) -> String {
        guard let percent = percent else {
            return "Battery --"
        }
        
        let clampedPercent = max(0, min(100, percent))
        
        if charging {
            return "\(clampedPercent)% ⚡"
        } else if clampedPercent < 20 {
            return "\(clampedPercent)% Low"
        } else {
            return "\(clampedPercent)%"
        }
    }
    
    public static func needsCharge(_ levels: [String: Int], below: Int) -> [String] {
        return levels.filter { $0.value < below }
            .map { $0.key }
            .sorted()
    }
}
