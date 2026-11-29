import Foundation

public enum PadSymmetry {
    public enum Mode: String, CaseIterable { case none, mirrorX, mirrorY, quad, radial3, radial6 }
    /// Copies of a pad point (0...1), the original first, around the centre (0.5, 0.5).
    public static func points(x: Double, y: Double, mode: Mode) -> [[Double]] {
        switch mode {
        case .none:
            return [[x, y]]
        case .mirrorX:
            return [[x, y], [1 - x, y]]
        case .mirrorY:
            return [[x, y], [x, 1 - y]]
        case .quad:
            return [[x, y], [1 - x, y], [x, 1 - y], [1 - x, 1 - y]]
        case .radial3, .radial6:
            let n = mode == .radial3 ? 3 : 6
            var result: [[Double]] = []
            for k in 0..<n {
                let angle = 2 * Double.pi * Double(k) / Double(n)
                let dx = x - 0.5
                let dy = y - 0.5
                let newX = 0.5 + dx * cos(angle) - dy * sin(angle)
                let newY = 0.5 + dx * sin(angle) + dy * cos(angle)
                result.append([newX, newY])
            }
            return result
        }
    }
}