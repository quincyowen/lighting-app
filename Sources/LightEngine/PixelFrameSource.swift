import Foundation

public struct PixelFrame: Equatable {
    public var width: Int
    public var height: Int
    public var rgba: [UInt8]
    public init(width: Int, height: Int, rgba: [UInt8]) { self.width = width; self.height = height; self.rgba = rgba }
    public static func solid(width: Int, height: Int, r: UInt8, g: UInt8, b: UInt8) -> PixelFrame {
        var rgba = [UInt8]()
        for _ in 0..<width * height {
            rgba.append(r)
            rgba.append(g)
            rgba.append(b)
            rgba.append(255)
        }
        return PixelFrame(width: width, height: height, rgba: rgba)
    }
}

public protocol PixelFrameSource: AnyObject {
    var name: String { get }
    func latestFrame() -> PixelFrame?
}

public final class StaticFrameSource: PixelFrameSource {
    public let name: String
    public var frame: PixelFrame?
    public init(name: String, frame: PixelFrame?) { self.name = name; self.frame = frame }
    public func latestFrame() -> PixelFrame? { frame }
}

public enum NDIPixelMap {
}

extension NDIPixelMap {
    public static func cells(from source: PixelFrameSource, cols: Int, rows: Int) -> [[Double]]? {
        guard let f = source.latestFrame() else { return nil }
        guard f.width > 0 && f.height > 0 else { return nil }
        guard f.rgba.count >= f.width * f.height * 4 else { return nil }
        return PixelSampler.grid(rgba: f.rgba, width: f.width, height: f.height, cols: cols, rows: rows)
    }
    
    public static func intensities(from source: PixelFrameSource, cols: Int, rows: Int) -> [Double]? {
        guard let cells = cells(from: source, cols: cols, rows: rows) else { return nil }
        return cells.map { max($0[0], $0[1], $0[2]) }
    }
}