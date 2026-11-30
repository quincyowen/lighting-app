import Foundation

public enum CTOMix {
    /// 0...1 amount of a correction that turns `base` Kelvin into `full` Kelvin at 100%.
    public static func amount(target: Double, base: Double, full: Double) -> Double {
        if target <= 0 || base <= 0 || full <= 0 {
            return 0
        }
        
        let mired = { (k: Double) -> Double in
            return 1_000_000 / k
        }
        
        let targetMired = mired(target)
        let baseMired = mired(base)
        let fullMired = mired(full)
        
        let shift = targetMired - baseMired
        let fullShift = fullMired - baseMired
        
        if fullShift == 0 {
            return 0
        } else {
            return max(0, min(1, shift / fullShift))
        }
    }
}
