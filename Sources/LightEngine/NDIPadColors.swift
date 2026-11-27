import Foundation

extension NDIPixelMap {
    public static func padColors(from source: PixelFrameSource, cols: Int, rows: Int) -> [PadRGB]? {
        return cells(from: source, cols: cols, rows: rows)?.map { PadRGB($0[0], $0[1], $0[2]) }
    }
    
    public static func padState(from source: PixelFrameSource, cols: Int, rows: Int, halfLife: Double) -> PadState? {
        guard let v = intensities(from: source, cols: cols, rows: rows) else { return nil }
        var s = PadState(cols: cols, rows: rows, halfLife: halfLife)
        s.paint(v)
        return s
    }
}