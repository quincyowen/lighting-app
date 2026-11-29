import Foundation

public enum WhiteMix {
    public static func levels(kelvin: Double, warm: Double = 2700, cool: Double = 6500) -> (warm: Double, cool: Double) {
        if warm <= 0 || cool <= warm {
            return (1, 0)
        }
        
        let mw = 1_000_000 / warm
        let mc = 1_000_000 / cool
        let k = min(cool, max(warm, kelvin))
        let mt = 1_000_000 / k
        
        let t = (mw - mt) / (mw - mc)
        return (warm: 1 - t, cool: t)
    }
}
