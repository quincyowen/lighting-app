import Foundation

public enum PhaserSteps {
    public static func value(steps: [Double], position: Double, transition: Double) -> Double {
        let n = steps.count
        if n == 0 { return 0 }
        
        let p = wrap(position) * Double(n)
        let i = min(n - 1, Int(p.rounded(.down)))
        let frac = p - Double(i)
        let tr = min(1, max(0, transition))
        
        if tr == 0 || frac < 1 - tr {
            return steps[i]
        } else {
            let k = (frac - (1 - tr)) / tr
            let next = steps[(i + 1) % n]
            return steps[i] + (next - steps[i]) * k
        }
    }
    
    public static func position(index: Int, count: Int, spread: Double, time: Double, speed: Double) -> Double {
        let offset = count > 0 ? Double(index) / Double(count) * spread : 0
        return wrap(time * speed + offset)
    }
}

private func wrap(_ x: Double) -> Double {
    return x - x.rounded(.down)
}