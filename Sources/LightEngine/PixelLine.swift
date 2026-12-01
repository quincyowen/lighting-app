import Foundation

public struct PixelCell: Equatable {
    public var x: Int
    public var y: Int
    public init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }
}

public enum PixelLine {
    /// Every cell from `from` to `to`, both included.
    public static func cells(from: PixelCell, to: PixelCell) -> [PixelCell] {
        var x = from.x
        var y = from.y
        let dx = abs(to.x - from.x)
        let sx = from.x < to.x ? 1 : -1
        let dy = -abs(to.y - from.y)
        let sy = from.y < to.y ? 1 : -1
        var err = dx + dy
        var result: [PixelCell] = []

        while true {
            result.append(PixelCell(x: x, y: y))
            if x == to.x && y == to.y {
                break
            }
            let e2 = 2 * err
            if e2 >= dy {
                err += dy
                x += sx
            }
            if e2 <= dx {
                err += dx
                y += sy
            }
        }

        return result
    }

    /// Same cells, keeping only 0 <= x < width and 0 <= y < height.
    public static func clipped(from: PixelCell, to: PixelCell, width: Int, height: Int) -> [PixelCell] {
        return cells(from: from, to: to).filter { $0.x >= 0 && $0.x < width && $0.y >= 0 && $0.y < height }
    }
}
