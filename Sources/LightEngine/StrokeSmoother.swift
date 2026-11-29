import Foundation

public struct StrokeSmoother {
    private var smoothing: Double
    private var spacing: Double
    private var lastSmoothed: [Double] = []
    private var lastEmitted: [Double] = []
    private var isFirstPoint: Bool = true
    
    public init(smoothing: Double = 0.5, spacing: Double = 0.02) {
        self.smoothing = smoothing < 0 ? 0 : (smoothing > 0.95 ? 0.95 : smoothing)
        self.spacing = spacing
    }
    
    /// Feed a raw touch point (pad coordinates 0...1); returns the smoothed points to draw, evenly spaced.
    public mutating func add(x: Double, y: Double) -> [[Double]] {
        let raw = [x, y]
        
        // Apply exponential smoothing
        var smoothed: [Double]
        if isFirstPoint {
            smoothed = raw
            lastEmitted = smoothed
            isFirstPoint = false
            lastSmoothed = smoothed
            return [smoothed]
        } else {
            let a = smoothing
            smoothed = [
                lastSmoothed[0] * a + raw[0] * (1 - a),
                lastSmoothed[1] * a + raw[1] * (1 - a)
            ]
        }
        lastSmoothed = smoothed
        
        // Handle spacing
        if spacing <= 0 {
            lastEmitted = smoothed
            return [smoothed]
        }
        
        let dx = smoothed[0] - lastEmitted[0]
        let dy = smoothed[1] - lastEmitted[1]
        let dist = sqrt(dx * dx + dy * dy)
        
        let n = Int((dist / spacing + 1e-9).rounded(.down))
        
        if n == 0 {
            return []
        }
        
        let unitDx = dx / dist
        let unitDy = dy / dist
        
        var result: [[Double]] = []
        for k in 1...n {
            let pointX = lastEmitted[0] + unitDx * spacing * Double(k)
            let pointY = lastEmitted[1] + unitDy * spacing * Double(k)
            result.append([pointX, pointY])
        }
        
        lastEmitted = result.last ?? smoothed
        
        return result
    }
    
    /// Finger lifted: the next add starts a new stroke.
    public mutating func end() {
        lastSmoothed.removeAll()
        lastEmitted.removeAll()
        isFirstPoint = true
    }
}